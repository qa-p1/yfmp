import 'dart:async';
import 'dart:io';

import 'package:home_widget/home_widget.dart';
import 'package:http/http.dart' as http;

import '../../../core/logging/log.dart';
import '../../audio/playback_controller.dart';

/// Writes now-playing data for the home-screen widgets (spec 04 §16),
/// throttled to once a second. Android reads SharedPreferences through
/// home_widget; art is saved as a file next to it.
class WidgetWriter {
  WidgetWriter(this.player, this.artDir);
  final PlaybackController player;
  final Directory artDir;
  StreamSubscription<Object?>? _sub;
  DateTime _last = DateTime(0);
  String? _artFor;
  Timer? _pending;

  static const appGroup = 'group.io.github.qap1.yfmp';
  static const androidProvider = 'NowPlayingWidget';

  bool get supported => Platform.isAndroid || Platform.isIOS;

  Future<void> start() async {
    if (!supported) return;
    if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroup);
    _sub = player.states.listen((_) => _schedule());
  }

  void _schedule() {
    final wait = const Duration(seconds: 1) - DateTime.now().difference(_last);
    _pending?.cancel();
    _pending = Timer(wait.isNegative ? Duration.zero : wait, () => unawaited(_write()));
  }

  Future<void> _write() async {
    _last = DateTime.now();
    final s = player.state;
    final t = s.track;
    try {
      await HomeWidget.saveWidgetData<String>('title', t?.title ?? 'Nothing playing');
      await HomeWidget.saveWidgetData<String>('artist', t?.artistLine ?? '');
      await HomeWidget.saveWidgetData<bool>('playing', s.playing);
      await HomeWidget.saveWidgetData<int>('position', player.position.position.inMilliseconds);
      await HomeWidget.saveWidgetData<int>('duration', s.duration.inMilliseconds);
      if (t?.artworkUrl != null && _artFor != t!.artworkUrl) {
        _artFor = t.artworkUrl;
        final f = File('${artDir.path}/widget_art.jpg');
        final uri = Uri.parse(t.artworkUrl!.replaceAll(RegExp(r'=w\d+-h\d+'), '=w256-h256'));
        if (uri.scheme == 'file') {
          await File(uri.toFilePath()).copy(f.path);
        } else {
          final res = await http.get(uri);
          if (res.statusCode == 200) await f.writeAsBytes(res.bodyBytes);
        }
        await HomeWidget.saveWidgetData<String>('art', f.path);
      }
      await HomeWidget.updateWidget(androidName: androidProvider, iOSName: 'YFMPWidget');
    } on Object catch (e) {
      Log.d('widget', 'update failed: $e');
    }
  }

  Future<void> dispose() async {
    _pending?.cancel();
    await _sub?.cancel();
  }
}
