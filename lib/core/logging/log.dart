import 'dart:async';
import 'dart:collection';
import 'dart:io';

/// Small logger with a memory ring buffer and a rotating file sink
/// (spec 05 §4.6). Secrets are redacted before anything is stored.
abstract final class Log {
  static final _ring = ListQueue<String>();
  static IOSink? _sink;
  static File? _file;
  static int _written = 0;
  static const _maxRing = 500;
  static const int _maxFileBytes = 2 * 1024 * 1024;

  static final _redactions = <RegExp>[
    RegExp(r'(sbp_|sb_secret_|sb_publishable_)[A-Za-z0-9_\-]+'),
    RegExp(r'eyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+'),
    RegExp(r'(key|token|sig|signature|password)=([^&\s]+)', caseSensitive: false),
    RegExp(r'https://[a-z0-9\-]+\.googlevideo\.com/\S+'),
  ];

  /// Starts writing to `<dir>/yfmp.log` (rotated to `yfmp.1.log`).
  static Future<void> attachFile(Directory dir) async {
    await dir.create(recursive: true);
    final f = File('${dir.path}/yfmp.log');
    if (f.existsSync() && f.lengthSync() > _maxFileBytes) {
      await f.rename('${dir.path}/yfmp.1.log');
    }
    _file = File('${dir.path}/yfmp.log');
    _written = _file!.existsSync() ? _file!.lengthSync() : 0;
    _sink = _file!.openWrite(mode: FileMode.append);
  }

  static String redact(String s) {
    var out = s;
    for (final r in _redactions) {
      out = out.replaceAllMapped(r, (m) {
        if (m.groupCount >= 2 && m.group(2) != null) return '${m.group(1)}=***';
        return '***';
      });
    }
    return out;
  }

  static void d(String tag, String msg) => _log('D', tag, msg);
  static void i(String tag, String msg) => _log('I', tag, msg);
  static void w(String tag, String msg, [Object? e]) => _log('W', tag, e == null ? msg : '$msg: $e');
  static void e(String tag, String msg, [Object? e, StackTrace? st]) => _log('E', tag, '$msg${e == null ? '' : ': $e'}${st == null ? '' : '\n$st'}');

  static void _log(String level, String tag, String msg) {
    final line =
        '${DateTime.now().toUtc().toIso8601String()} $level/$tag '
        '${redact(msg)}';
    _ring.addLast(line);
    if (_ring.length > _maxRing) _ring.removeFirst();
    final sink = _sink;
    if (sink != null) {
      sink.writeln(line);
      _written += line.length + 1;
      if (_written > _maxFileBytes) unawaited(_rotate());
    }
    assert(() {
      // Debug builds mirror logs to the console.
      // ignore: avoid_print
      print(line);
      return true;
    }(), '');
  }

  static Future<void> _rotate() async {
    final f = _file;
    final sink = _sink;
    if (f == null || sink == null) return;
    _sink = null;
    await sink.close();
    await f.rename('${f.parent.path}/yfmp.1.log');
    await attachFile(f.parent);
  }

  static List<String> recent() => List.unmodifiable(_ring);

  static String? get filePath => _file?.path;
}
