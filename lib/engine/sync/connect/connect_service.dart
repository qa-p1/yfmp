import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/logging/log.dart';
import '../../../data/repositories/library_repository.dart';
import '../../audio/playback_controller.dart';
import '../../audio/queue.dart';
import '../sync_engine.dart';

/// Another device as seen through presence (spec 07 §6.1).
class RemoteDevice {
  const RemoteDevice(this.json);
  final Map<String, Object?> json;

  String get id => json['device']! as String;
  String get name => json['name'] as String? ?? 'Device';
  String get platform => json['platform'] as String? ?? '';
  bool get playing => json['playing'] == true;
  Map<String, Object?>? get track => (json['track'] as Map?)?.cast();
  int get durationMs => (json['durationMs'] as num?)?.toInt() ?? 0;
  double get volume => (json['volume'] as num?)?.toDouble() ?? 100;
  bool get shuffle => json['shuffle'] == true;
  String get repeat => json['repeat'] as String? ?? 'off';

  /// Interpolated position while playing.
  Duration get position {
    final pos = (json['positionMs'] as num?)?.toInt() ?? 0;
    final at = (json['positionAt'] as num?)?.toInt() ?? 0;
    final extra = playing ? DateTime.now().millisecondsSinceEpoch - at : 0;
    return Duration(milliseconds: (pos + extra).clamp(0, durationMs == 0 ? 1 << 40 : durationMs));
  }
}

/// Presence, remote commands and handoff over the private Realtime
/// channel `yfmp:<user id>` (spec 07 §6).
class ConnectService {
  ConnectService({required this.sync, required this.player, required this.library, required this.deviceId, required this.deviceName, required this.platform, required this.appVersion});

  final SyncEngine sync;
  final PlaybackController player;
  final LibraryRepository library;
  final String deviceId;
  String Function() deviceName;
  final String platform;
  final String appVersion;

  RealtimeChannel? _channel;
  final _devices = StreamController<List<RemoteDevice>>.broadcast();
  List<RemoteDevice> _list = const [];
  List<RemoteDevice> get devices => _list;
  Stream<List<RemoteDevice>> get deviceStream => _devices.stream;

  /// Device currently being controlled (null = this device).
  String? target;
  final _targetCtrl = StreamController<String?>.broadcast();
  Stream<String?> get targetStream => _targetCtrl.stream;

  final _acks = <String, Completer<bool>>{};
  final _seen = <String>{};
  StreamSubscription<Object?>? _stateSub;
  Timer? _presenceTimer;
  DateTime _lastTrack = DateTime(0);

  bool get active => _channel != null;

  Future<void> start() async {
    final c = sync.client;
    final uid = sync.userId;
    if (c == null || uid == null || _channel != null) return;
    await c.realtime.setAuth(c.auth.currentSession?.accessToken);
    final ch = c.channel('yfmp:$uid', opts: const RealtimeChannelConfig(private: true));
    _channel = ch;
    ch
      ..onPresenceSync((_) => _refreshDevices())
      ..onPresenceJoin((_) => _refreshDevices())
      ..onPresenceLeave((_) => _refreshDevices())
      ..onBroadcast(event: 'cmd', callback: (p) => unawaited(_onCommand(p)))
      ..onBroadcast(event: 'ack', callback: _onAck)
      ..onBroadcast(event: 'nudge', callback: (_) => unawaited(sync.syncNow()))
      ..subscribe((status, err) {
        if (status == RealtimeSubscribeStatus.subscribed) unawaited(_track(force: true));
        if (err != null) Log.w('connect', 'channel error', err);
      });
    sync.onPushed = () => unawaited(ch.sendBroadcastMessage(event: 'nudge', payload: {'from': deviceId}));
    _stateSub = player.states.listen((_) => unawaited(_track()));
    _presenceTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (player.state.playing) unawaited(_track(force: true));
    });
  }

  Future<void> stop() async {
    await _stateSub?.cancel();
    _presenceTimer?.cancel();
    final ch = _channel;
    _channel = null;
    if (ch != null) await sync.client?.removeChannel(ch);
    _list = const [];
    _devices.add(_list);
  }

  void _refreshDevices() {
    final ch = _channel;
    if (ch == null) return;
    final out = <String, RemoteDevice>{};
    for (final s in ch.presenceState()) {
      for (final p in s.presences) {
        final d = RemoteDevice(Map<String, Object?>.from(p.payload));
        if (d.json['device'] is String && d.id != deviceId) out[d.id] = d;
      }
    }
    _list = out.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    _devices.add(_list);
    if (target != null && !out.containsKey(target)) setTarget(null);
  }

  Future<void> _track({bool force = false}) async {
    final ch = _channel;
    if (ch == null) return;
    if (!force && DateTime.now().difference(_lastTrack) < const Duration(seconds: 2)) return;
    _lastTrack = DateTime.now();
    final s = player.state;
    final t = s.track;
    await ch.track({
      'device': deviceId,
      'name': deviceName(),
      'platform': platform,
      'app': appVersion,
      'playing': s.playing,
      if (t != null) 'track': {'id': t.id, 'title': t.title, 'artists': t.artistLine, 'art': t.artworkUrl},
      'positionMs': player.position.position.inMilliseconds,
      'positionAt': DateTime.now().millisecondsSinceEpoch,
      'durationMs': s.duration.inMilliseconds,
      'volume': s.volume,
      'shuffle': s.shuffle,
      'repeat': s.repeat.name,
      'queueVersion': s.queueVersion,
      'canBeTarget': true,
    });
  }

  void setTarget(String? id) {
    target = id;
    _targetCtrl.add(id);
  }

  RemoteDevice? get targetDevice => _list.where((d) => d.id == target).firstOrNull;

  /// Sends a command and waits up to 2 s for the ack.
  Future<bool> send(String type, [Map<String, Object?> args = const {}, String? to]) async {
    final ch = _channel;
    final dest = to ?? target;
    if (ch == null || dest == null) return false;
    final id = newId();
    final done = _acks[id] = Completer<bool>();
    await ch.sendBroadcastMessage(event: 'cmd', payload: {'id': id, 'from': deviceId, 'to': dest, 'type': type, 'args': args, 'at': DateTime.now().millisecondsSinceEpoch});
    try {
      return await done.future.timeout(const Duration(seconds: 2));
    } on TimeoutException {
      return false;
    } finally {
      _acks.remove(id);
    }
  }

  /// "Play on <device>": the source pauses only after the target acks.
  Future<bool> transferTo(String device) async {
    final snap = player.snapshot()..['at'] = DateTime.now().millisecondsSinceEpoch;
    final ok = await send('transfer', {'snapshot': snap, 'playing': player.state.playing}, device);
    if (ok) {
      await player.pause();
      setTarget(device);
    }
    return ok;
  }

  void _onAck(Map<String, dynamic> p) {
    final id = p['id'];
    if (id is String) _acks[id]?.complete(p['ok'] == true);
  }

  Future<void> _onCommand(Map<String, dynamic> p) async {
    final id = p['id'];
    if (p['to'] != deviceId || id is! String || !_seen.add(id)) return;
    final at = (p['at'] as num?)?.toInt() ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - at > 10000) return;
    final args = (p['args'] as Map?)?.cast<String, Object?>() ?? const {};
    var ok = true;
    String? error;
    try {
      switch (p['type']) {
        case 'play':
          await player.play();
        case 'pause':
          await player.pause();
        case 'toggle':
          await player.toggle();
        case 'next':
          await player.next();
        case 'previous':
          await player.previous();
        case 'seek':
          await player.seek(Duration(milliseconds: (args['ms']! as num).toInt()));
        case 'setVolume':
          await player.setVolume((args['volume']! as num).toDouble());
        case 'setShuffle':
          player.setShuffle(args['on'] == true);
        case 'setRepeat':
          player.setRepeat(RepeatMode.values.byName(args['mode']! as String));
        case 'enqueue':
          final ids = (args['ids']! as List).cast<String>();
          player.addToQueue(await library.tracksByIds(ids));
        case 'transfer':
          final snap = (args['snapshot']! as Map).cast<String, Object?>();
          final sentAt = (snap['at'] as num?)?.toInt() ?? at;
          final pos = (snap['position'] as num?)?.toInt() ?? 0;
          snap['position'] = pos + (args['playing'] == true ? DateTime.now().millisecondsSinceEpoch - sentAt : 0);
          await player.restoreSnapshot(snap, play: args['playing'] == true);
        default:
          ok = false;
          error = 'unknown command';
      }
    } on Object catch (e) {
      ok = false;
      error = '$e';
    }
    await _channel?.sendBroadcastMessage(event: 'ack', payload: {'id': id, 'ok': ok, 'error': ?error});
    _seen.length > 500 ? _seen.clear() : null;
  }
}
