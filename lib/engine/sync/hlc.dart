import 'dart:math';

/// Hybrid logical clock (spec 06 §2): `<13-digit ms>-<4-hex counter>-<8-char
/// device>`. Strings sort lexicographically in causal order and tolerate
/// device clock skew.
class Hlc {
  Hlc(String deviceId, {int Function()? now}) : _device = '${deviceId.replaceAll('-', '')}00000000'.substring(0, 8), _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final String _device;
  final int Function() _now;
  int _ms = 0;
  int _counter = 0;

  /// Stamp for a local change.
  String tick() {
    final wall = _now();
    if (wall > _ms) {
      _ms = wall;
      _counter = 0;
    } else {
      _counter++;
    }
    return format(_ms, _counter, _device);
  }

  /// Merges a remote stamp so later local stamps sort after it.
  void observe(String remote) {
    final p = parse(remote);
    if (p == null) return;
    final wall = _now();
    final maxMs = max(max(_ms, p.$1), wall);
    if (maxMs == _ms && maxMs == p.$1) {
      _counter = max(_counter, p.$2) + 1;
    } else if (maxMs == _ms) {
      _counter++;
    } else if (maxMs == p.$1) {
      _counter = p.$2 + 1;
    } else {
      _counter = 0;
    }
    _ms = maxMs;
  }

  static String format(int ms, int counter, String device) => '${ms.toString().padLeft(13, '0')}-${counter.toRadixString(16).padLeft(4, '0')}-$device';

  static (int, int, String)? parse(String s) {
    final m = RegExp(r'^(\d{13})-([0-9a-f]{4})-(.{8})$').firstMatch(s);
    if (m == null) return null;
    return (int.parse(m.group(1)!), int.parse(m.group(2)!, radix: 16), m.group(3)!);
  }
}
