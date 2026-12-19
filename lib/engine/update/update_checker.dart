import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';
import '../../data/db/database.dart';

class AvailableUpdate {
  const AvailableUpdate({required this.version, required this.notes, required this.pageUrl, required this.assets, required this.prerelease});
  final String version;
  final String notes;
  final String pageUrl;
  final Map<String, String> assets; // name → download URL
  final bool prerelease;
}

/// The release this build came from, such as `0.3.0-beta.2`. CI passes the
/// tag with `--dart-define=YFMP_TAG`, because the platform version string
/// can't carry `-beta.N` on iOS; without a tag it's [appVersion].
String releaseVersion(String appVersion, {String tag = const String.fromEnvironment('YFMP_TAG')}) => tag.trim().isEmpty ? appVersion : tag.trim().replaceFirst(RegExp('^[vV]'), '');

/// Semantic version compare (SemVer 2 precedence): a leading `v` and build
/// metadata are ignored, missing parts count as 0, and pre-releases sort
/// before the release, with numeric identifiers compared as numbers
/// (`beta.2` < `beta.10`).
int compareVersions(String a, String b) {
  (List<int>, List<String>) parse(String v) {
    final s = v.trim().replaceFirst(RegExp('^[vV]'), '').split('+').first;
    final dash = s.indexOf('-');
    final core = (dash < 0 ? s : s.substring(0, dash)).split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pre = dash < 0 ? <String>[] : s.substring(dash + 1).split('.');
    return (core, pre);
  }

  final (xa, pa) = parse(a);
  final (xb, pb) = parse(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < xa.length ? xa[i] : 0).compareTo(i < xb.length ? xb[i] : 0);
    if (d != 0) return d.sign;
  }
  if (pa.isEmpty || pb.isEmpty) return pa.isEmpty == pb.isEmpty ? 0 : (pa.isEmpty ? 1 : -1);
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    final na = int.tryParse(pa[i]);
    final nb = int.tryParse(pb[i]);
    final d = na != null && nb != null ? na.compareTo(nb) : (na != null ? -1 : (nb != null ? 1 : pa[i].compareTo(pb[i])));
    if (d != 0) return d.sign;
  }
  return pa.length.compareTo(pb.length).sign;
}

/// GitHub couldn't be reached, or answered with something unreadable.
class UpdateCheckFailed implements Exception {
  const UpdateCheckFailed(this.detail);
  final String detail;
  @override
  String toString() => 'UpdateCheckFailed: $detail';
}

/// GitHub Releases checker (spec 04 §17). Never installs without a tap.
class UpdateChecker {
  UpdateChecker(this.db, this.currentVersion, {http.Client? client}) : _http = client ?? http.Client();

  final AppDatabase db;
  final String currentVersion;
  final http.Client _http;
  static const repo = 'qa-p1/yfmp';

  /// The newest release above this build, or null when this is the newest.
  /// Throws [UpdateCheckFailed] when GitHub couldn't be asked, so a failed
  /// check never reads as "up to date"; a background check falls back to
  /// what the last good one found.
  Future<AvailableUpdate?> check({required bool beta, bool force = false}) async {
    final last = int.tryParse(await db.kvGet('update_checked_at') ?? '') ?? 0;
    if (!force && DateTime.now().millisecondsSinceEpoch - last < 6 * 3600 * 1000) return lastFound(beta: beta);
    final http.Response res;
    try {
      final path = beta ? 'releases?per_page=10' : 'releases/latest';
      res = await _http.get(Uri.parse('https://api.github.com/repos/$repo/$path'), headers: {'Accept': 'application/vnd.github+json'}).timeout(const Duration(seconds: 15));
    } on Object catch (e) {
      Log.i('update', 'check failed: $e');
      throw UpdateCheckFailed('$e');
    }
    // No stable release yet: GitHub answers 404 for "latest".
    if (res.statusCode == 404 && !beta) {
      await db.kvSet('update_checked_at', '${DateTime.now().millisecondsSinceEpoch}');
      await db.kvDelete('update_available');
      return null;
    }
    if (res.statusCode != 200) {
      Log.i('update', 'check failed: HTTP ${res.statusCode}');
      throw UpdateCheckFailed('HTTP ${res.statusCode}');
    }
    await db.kvSet('update_checked_at', '${DateTime.now().millisecondsSinceEpoch}');
    try {
      final body = jsonDecode(res.body);
      final releases = body is List ? body.cast<Map<String, Object?>>() : [(body as Map).cast<String, Object?>()];
      for (final r in releases) {
        if (r['draft'] == true) continue;
        if (r['prerelease'] == true && !beta) continue;
        final tag = r['tag_name']! as String;
        if (compareVersions(tag, currentVersion) <= 0) break;
        final u = AvailableUpdate(
          version: tag.replaceFirst(RegExp('^[vV]'), ''),
          notes: r['body'] as String? ?? '',
          pageUrl: r['html_url']! as String,
          prerelease: r['prerelease'] == true,
          assets: {for (final a in (r['assets'] as List<Object?>? ?? const []).cast<Map<String, Object?>>()) a['name']! as String: a['browser_download_url']! as String},
        );
        await db.kvSet('update_available', jsonEncode({'v': u.version, 'n': u.notes, 'p': u.pageUrl, 'a': u.assets, 'pre': u.prerelease}));
        return u;
      }
    } on Object catch (e) {
      Log.i('update', 'unreadable release list: $e');
      throw UpdateCheckFailed('$e');
    }
    await db.kvDelete('update_available');
    return null;
  }

  /// What the last successful check found, without asking GitHub.
  Future<AvailableUpdate?> lastFound({bool beta = true}) async {
    final raw = await db.kvGet('update_available');
    if (raw == null) return null;
    final j = (jsonDecode(raw) as Map).cast<String, Object?>();
    if (compareVersions(j['v']! as String, currentVersion) <= 0) return null;
    // A beta found earlier isn't an update once betas are turned off.
    if (j['pre'] == true && !beta) return null;
    return AvailableUpdate(version: j['v']! as String, notes: j['n']! as String, pageUrl: j['p']! as String, assets: (j['a']! as Map).cast(), prerelease: j['pre'] == true);
  }

  /// Downloads [assetName] and verifies it against `SHA256SUMS.txt`.
  Future<List<int>> downloadVerified(AvailableUpdate u, String assetName) async {
    final sums = u.assets['SHA256SUMS.txt'];
    final url = u.assets[assetName];
    if (sums == null || url == null) throw StateError('Release is missing $assetName or its checksum');
    final sumText = (await _http.get(Uri.parse(sums))).body;
    final expected = RegExp('^([0-9a-f]{64})\\s+\\*?${RegExp.escape(assetName)}\$', multiLine: true).firstMatch(sumText)?.group(1);
    if (expected == null) throw StateError('No checksum for $assetName');
    final bytes = (await _http.get(Uri.parse(url))).bodyBytes;
    if (sha256.convert(bytes).toString() != expected) throw StateError('Checksum mismatch for $assetName');
    return bytes;
  }
}
