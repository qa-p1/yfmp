import 'dart:io';

/// "3:41", "1:02:03".
String formatClock(Duration d) {
  final neg = d.isNegative;
  final x = d.abs();
  final h = x.inHours;
  final m = x.inMinutes.remainder(60);
  final s = x.inSeconds.remainder(60).toString().padLeft(2, '0');
  final body = h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
  return neg ? '-$body' : body;
}

/// "41 min", "1 hr 12 min" (spec 03 §13).
String formatLength(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h == 0) return '${d.inMinutes.clamp(1, 59)} min';
  return m == 0 ? '$h hr' : '$h hr $m min';
}

String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var v = bytes / 1024;
  var i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1)} ${units[i]}';
}

String timeAgo(DateTime t, {DateTime? now}) {
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays < 30) return '${plural(d.inDays, 'day')} ago';
  return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}

Future<int> dirSize(String path) async {
  final d = Directory(path);
  if (!d.existsSync()) return 0;
  var total = 0;
  await for (final e in d.list(recursive: true, followLinks: false)) {
    if (e is File) total += await e.length();
  }
  return total;
}

/// YouTube artwork URLs carry their size (`=w544-h544`); ask for the size
/// actually drawn so decoding stays cheap (spec 10 §5).
String sizedArtwork(String url, int px) {
  if (url.startsWith('file:')) return url;
  final p = px.clamp(60, 1200);
  if (RegExp(r'=w\d+-h\d+').hasMatch(url)) return url.replaceFirst(RegExp(r'=w\d+-h\d+'), '=w$p-h$p');
  if (RegExp(r'=s\d+').hasMatch(url)) return url.replaceFirst(RegExp(r'=s\d+'), '=s$p');
  return url;
}
