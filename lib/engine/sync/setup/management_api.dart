import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/errors/app_failure.dart';

class SupabaseProject {
  const SupabaseProject({required this.ref, required this.name, required this.region, required this.status});
  final String ref;
  final String name;
  final String region;
  final String status;
  bool get healthy => status == 'ACTIVE_HEALTHY';
  bool get paused => status.contains('PAUSE') || status == 'INACTIVE';
  String get url => 'https://$ref.supabase.co';
}

class SetupFailure implements Exception {
  const SetupFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Supabase Management API calls used once during sync setup (spec 07 §2).
/// The personal access token lives only in this object; call [forget].
class ManagementApi {
  ManagementApi(String token, {http.Client? client}) : _token = token, _http = client ?? http.Client();

  String? _token;
  final http.Client _http;
  static final Uri _base = Uri.parse('https://api.supabase.com/v1/');

  static bool looksLikeToken(String t) => RegExp(r'^sbp_[A-Za-z0-9_]{30,}$').hasMatch(t.trim());

  static const migrations = ['0001_init'];

  void forget() => _token = null;

  Future<Object?> _call(String method, String path, {Object? body, Map<String, String>? headers}) async {
    final t = _token;
    if (t == null) throw StateError('token forgotten');
    final req = http.Request(method, _base.resolve(path))..headers.addAll({'Authorization': 'Bearer $t', 'Content-Type': 'application/json', ...?headers});
    if (body != null) req.body = jsonEncode(body);
    final http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(req).timeout(const Duration(seconds: 30)));
    } on Object catch (e) {
      throw NetworkFailure('$e');
    }
    if (res.statusCode == 401 || res.statusCode == 403) {
      throw const SetupFailure("That token didn't work. Generate a new one and paste it again.");
    }
    if (res.statusCode >= 400) {
      if (res.body.toLowerCase().contains('paus')) {
        throw const SetupFailure('This project is paused. Restore it in Supabase, then try again.');
      }
      throw SetupFailure('Supabase said no (${res.statusCode}). Try again in a minute.');
    }
    return res.body.isEmpty ? null : jsonDecode(res.body);
  }

  Future<List<SupabaseProject>> projects() async {
    final list = (await _call('GET', 'projects'))! as List<Object?>;
    return [
      for (final p in list.cast<Map<String, Object?>>())
        SupabaseProject(ref: p['id']! as String, name: p['name'] as String? ?? p['id']! as String, region: p['region'] as String? ?? '', status: p['status'] as String? ?? ''),
    ];
  }

  /// The publishable key (fallback: legacy anon). Secret keys are never kept.
  Future<String> publishableKey(String ref) async {
    final keys = ((await _call('GET', 'projects/$ref/api-keys?reveal=true'))! as List<Object?>).cast<Map<String, Object?>>();
    final pub = keys.where((k) => k['type'] == 'publishable').firstOrNull ?? keys.where((k) => k['name'] == 'anon' || k['type'] == 'legacy' && k['name'] == 'anon').firstOrNull;
    final key = pub?['api_key'] as String?;
    if (key == null) throw const SetupFailure("Couldn't find this project's publishable key.");
    return key;
  }

  Future<List<String>> appliedMigrations(String ref) async {
    final list = (await _call('GET', 'projects/$ref/database/migrations')) as List<Object?>? ?? const [];
    return [for (final m in list.cast<Map<String, Object?>>()) '${m['name']}'];
  }

  /// Applies bundled migrations that the project doesn't have yet.
  Future<void> applyMigrations(String ref, Future<String> Function(String file) loadSql, {void Function(String)? onStep}) async {
    final done = await appliedMigrations(ref);
    for (final m in migrations) {
      final name = 'yfmp_$m';
      if (done.contains(name)) continue;
      onStep?.call(name);
      final sql = await loadSql('supabase/migrations/$m.sql');
      await _call('POST', 'projects/$ref/database/migrations', body: {'name': name, 'query': sql}, headers: {'Idempotency-Key': '$ref-$name'});
    }
  }

  Future<void> configureAuth(String ref, {required bool disableSignup}) =>
      _call('PATCH', 'projects/$ref/config/auth', body: {'external_email_enabled': true, 'mailer_autoconfirm': true, 'password_min_length': 10, 'disable_signup': disableSignup});
}
