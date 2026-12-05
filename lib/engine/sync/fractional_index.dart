import 'dart:math';

/// Fractional indexing for playlist order (spec 06 §3). Keys are base-62
/// strings that never end in '0'; a key strictly between any two keys
/// always exists, so reorders on two devices merge without renumbering.
/// Algorithm after rocicorp/fractional-indexing's `midpoint`.
abstract final class FractionalIndex {
  static const digits = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  static const _base = 62;

  static int _i(String c) => digits.indexOf(c);

  /// A key strictly between [a] and [b]; null means the open end.
  static String between(String? a, String? b) {
    final lo = a ?? '';
    if (b != null && lo.compareTo(b) >= 0) {
      throw ArgumentError('a must sort before b: $a >= $b');
    }
    return _mid(lo, b);
  }

  static String _mid(String a, String? b) {
    if (b != null) {
      var n = 0;
      while (n < b.length && (n < a.length ? a[n] : '0') == b[n]) {
        n++;
      }
      if (n > 0) {
        return b.substring(0, n) + _mid(a.substring(min(n, a.length)), b.substring(n));
      }
    }
    final da = a.isNotEmpty ? _i(a[0]) : 0;
    final db = b != null ? _i(b[0]) : _base;
    if (db - da > 1) return digits[(da + db) ~/ 2];
    if (b != null && b.length > 1) return b[0];
    return digits[da] + _mid(a.length > 1 ? a.substring(1) : '', null);
  }

  /// [n] increasing keys appended after [after].
  static List<String> spread(int n, {String? after}) {
    final out = <String>[];
    var prev = after;
    for (var i = 0; i < n; i++) {
      prev = between(prev, null);
      out.add(prev);
    }
    return out;
  }
}
