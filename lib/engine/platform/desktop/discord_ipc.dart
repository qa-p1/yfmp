import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../../core/logging/log.dart';

/// Minimal Discord Rich Presence over the local IPC socket (no native
/// library). Opcodes: 0 handshake, 1 frame. Silently does nothing when
/// Discord isn't running or no application id is configured.
class DiscordIpc {
  DiscordIpc(this.clientId);

  /// YFMP's Discord application id. Empty disables the feature.
  final String clientId;
  Socket? _socket;
  RandomAccessFile? _pipe;
  bool get _connected => _socket != null || _pipe != null;

  Future<bool> _connect() async {
    if (_connected) return true;
    if (clientId.isEmpty) return false;
    for (var i = 0; i < 10; i++) {
      try {
        if (Platform.isWindows) {
          _pipe = await File(
            r'\\.\pipe\discord-ipc-'
            '$i',
          ).open(mode: FileMode.append);
        } else {
          final dir = Platform.environment['XDG_RUNTIME_DIR'] ?? Platform.environment['TMPDIR'] ?? '/tmp';
          _socket = await Socket.connect(InternetAddress('$dir/discord-ipc-$i', type: InternetAddressType.unix), 0).timeout(const Duration(seconds: 2));
          _socket!.listen((_) {}, onError: (_) => _drop(), onDone: _drop, cancelOnError: true);
        }
        await _send(0, {'v': 1, 'client_id': clientId});
        return true;
      } on Object {
        _drop();
      }
    }
    return false;
  }

  void _drop() {
    _socket?.destroy();
    _socket = null;
    unawaited(_pipe?.close());
    _pipe = null;
  }

  Future<void> _send(int op, Map<String, Object?> payload) async {
    final body = utf8.encode(jsonEncode(payload));
    final header = ByteData(8)
      ..setInt32(0, op, Endian.little)
      ..setInt32(4, body.length, Endian.little);
    final frame = [...header.buffer.asUint8List(), ...body];
    if (_socket != null) {
      _socket!.add(frame);
      await _socket!.flush();
    } else {
      await _pipe?.writeFrom(frame);
      await _pipe?.flush();
    }
  }

  /// Shows "Listening to <title> / by <artist>" with elapsed time.
  Future<void> setActivity({required String title, required String artist, required Duration elapsed, Duration? duration}) async {
    try {
      if (!await _connect()) return;
      final start = DateTime.now().subtract(elapsed).millisecondsSinceEpoch;
      await _send(1, {
        'cmd': 'SET_ACTIVITY',
        'nonce': '${DateTime.now().microsecondsSinceEpoch}',
        'args': {
          'pid': pid,
          'activity': {
            'type': 2,
            'details': _clip(title),
            'state': _clip('by $artist'),
            'timestamps': {'start': start, if (duration != null && duration > Duration.zero) 'end': start + duration.inMilliseconds},
            'assets': {'large_image': 'yfmp', 'large_text': 'YFMP'},
          },
        },
      });
    } on Object catch (e) {
      Log.d('discord', 'set activity failed: $e');
      _drop();
    }
  }

  Future<void> clear() async {
    if (!_connected) return;
    try {
      await _send(1, {
        'cmd': 'SET_ACTIVITY',
        'nonce': '${DateTime.now().microsecondsSinceEpoch}',
        'args': {'pid': pid},
      });
    } on Object {
      _drop();
    }
  }

  Future<void> close() async {
    await clear();
    _drop();
  }

  static String _clip(String s) => s.length <= 128 ? (s.length < 2 ? '$s  ' : s) : '${s.substring(0, 127)}…';
}
