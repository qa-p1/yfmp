import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// One cover at any size: the address without YouTube's size suffix
/// (`=w120-h120-…`, `=s120`).
String artworkBaseKey(String url) {
  final u = url.startsWith('//') ? 'https:$url' : url;
  return u.replaceFirst(RegExp(r'=(w\d+-h\d+|s\d+)[^/]*$'), '');
}

String _hash(String s) => sha1.convert(utf8.encode(s)).toString();

/// Cover art on disk, so artwork shows offline and isn't fetched twice.
///
/// Two shelves: [cacheDir] holds covers as shown (one file per address and
/// size, pruned oldest first); [keepDir] holds the big cover of every
/// downloaded song, kept for good and used for that cover at any size.
class ArtworkStore {
  ArtworkStore({required this.cacheDir, required this.keepDir, required this.fetch});

  final Directory cacheDir;
  final Directory keepDir;
  final Future<Uint8List> Function(String url) fetch;

  /// Fetches over [client], failing on anything but a 200 with a body.
  static Future<Uint8List> Function(String url) httpFetcher(http.Client client) => (url) async {
    final res = await client.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200 || res.bodyBytes.isEmpty) throw HttpException('artwork ${res.statusCode}', uri: Uri.parse(url));
    return res.bodyBytes;
  };

  /// Set once at start-up; artwork widgets fall back to plain network
  /// images while it's null (tests, previews).
  static ArtworkStore? shared;

  final _inFlight = <String, Future<Uint8List>>{};

  File _cached(String url) => File('${cacheDir.path}/${_hash(url)}');
  File _kept(String url) => File('${keepDir.path}/${_hash(artworkBaseKey(url))}');

  /// The cover's bytes: a kept download cover, else this size from disk,
  /// else from the network (then saved). Throws when offline with nothing
  /// on disk.
  Future<Uint8List> load(String url) => _inFlight[url] ??= _load(url).whenComplete(() {
    _inFlight.remove(url);
  });

  Future<Uint8List> _load(String url) async {
    final kept = _kept(url);
    if (kept.existsSync()) return kept.readAsBytes();
    final f = _cached(url);
    if (f.existsSync()) {
      // Touch it so pruning goes by last use.
      try {
        f.setLastModifiedSync(DateTime.now());
      } on FileSystemException {
        // Read-only clock or file: order by age instead.
      }
      return f.readAsBytes();
    }
    final bytes = await fetch(url);
    await _write(f, bytes);
    return bytes;
  }

  /// Keeps a downloaded song's cover for good.
  Future<void> keep(String url, Uint8List bytes) => _write(_kept(url), bytes);

  Future<void> _write(File f, Uint8List bytes) async {
    if (bytes.isEmpty) return;
    try {
      await f.parent.create(recursive: true);
      final part = File('${f.path}.part');
      await part.writeAsBytes(bytes, flush: true);
      await part.rename(f.path);
    } on FileSystemException {
      // A full disk only costs a refetch later.
    }
  }

  int cacheBytes() {
    if (!cacheDir.existsSync()) return 0;
    return cacheDir.listSync().whereType<File>().fold(0, (a, f) => a + f.lengthSync());
  }

  /// Drops the least recently used cached covers until the shelf fits.
  Future<void> prune({int maxBytes = 200 << 20}) async {
    if (!cacheDir.existsSync()) return;
    final files = cacheDir.listSync().whereType<File>().map((f) => (f, f.statSync())).toList()..sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
    var total = files.fold<int>(0, (a, f) => a + f.$2.size);
    for (final (f, st) in files) {
      if (total <= maxBytes) break;
      try {
        await f.delete();
        total -= st.size;
      } on FileSystemException {
        // In use; next time.
      }
    }
  }

  Future<void> clearCache() async {
    if (cacheDir.existsSync()) await cacheDir.delete(recursive: true);
  }

  /// Both shelves, for Erase everything.
  Future<void> clearAll() async {
    await clearCache();
    if (keepDir.existsSync()) await keepDir.delete(recursive: true);
  }
}
