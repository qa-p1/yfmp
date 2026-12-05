import 'dart:async';

import 'package:audio_service/audio_service.dart' as svc;

import '../../../data/repositories/library_repository.dart';
import '../../../data/repositories/playlist_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../audio/playback_controller.dart';
import '../../audio/queue.dart';
import '../../models.dart';
import '../../recommendations/mixes.dart';
import '../../youtube/youtube_music.dart';

svc.MediaItem toMediaItem(Track t) => svc.MediaItem(
  id: t.id,
  title: t.title,
  artist: t.artistLine,
  album: t.albumTitle,
  duration: t.durationMs == null ? null : Duration(milliseconds: t.durationMs!),
  artUri: t.artworkUrl == null ? null : Uri.tryParse(t.artworkUrl!),
);

/// Bridges [PlaybackController] to the OS: lock screen, notification,
/// headset buttons, MPRIS on Linux, and the Android Auto browse tree
/// (spec 04 §16).
class YfmpAudioHandler extends svc.BaseAudioHandler with svc.SeekHandler {
  YfmpAudioHandler({required this.player, required this.library, required this.playlists, required this.mixes, required this.yt}) {
    player.states.listen(_onState);
    player.positions.listen((p) {
      final now = DateTime.now();
      if (now.difference(_lastPos) < const Duration(seconds: 1)) return;
      _lastPos = now;
      _publish();
    });
    _liked = library.watchLikedIds().listen((ids) {
      _likedIds = ids;
      _publish();
    });
  }

  final PlaybackController player;
  final LibraryRepository library;
  final PlaylistRepository playlists;
  final MixesBuilder mixes;
  final YouTubeMusic yt;
  late final StreamSubscription<Set<String>> _liked;
  Set<String> _likedIds = {};
  DateTime _lastPos = DateTime(0);
  String? _lastTrackId;
  int _lastQueueVersion = -1;

  static const likeAction = 'like';

  void _onState(dynamic _) {
    final s = player.state;
    final t = s.track;
    if (t?.id != _lastTrackId || (t != null && mediaItem.value?.duration != s.duration && s.duration > Duration.zero)) {
      _lastTrackId = t?.id;
      mediaItem.add(t == null ? null : toMediaItem(t).copyWith(duration: s.duration > Duration.zero ? s.duration : null));
    }
    if (s.queueVersion != _lastQueueVersion) {
      _lastQueueVersion = s.queueVersion;
      final q = player.queue;
      queue.add([
        for (final t in [?q.current, ...q.upcoming.map((u) => u.track)].take(100)) toMediaItem(t),
      ]);
    }
    _publish();
  }

  void _publish() {
    final s = player.state;
    final liked = s.track != null && _likedIds.contains(s.track!.id);
    playbackState.add(
      svc.PlaybackState(
        controls: [
          svc.MediaControl.skipToPrevious,
          if (s.playing) svc.MediaControl.pause else svc.MediaControl.play,
          svc.MediaControl.skipToNext,
          svc.MediaControl.custom(androidIcon: liked ? 'drawable/ic_heart_fill' : 'drawable/ic_heart', label: liked ? 'Unlike' : 'Like', name: likeAction),
        ],
        systemActions: const {svc.MediaAction.seek, svc.MediaAction.seekForward, svc.MediaAction.seekBackward, svc.MediaAction.setShuffleMode, svc.MediaAction.setRepeatMode},
        androidCompactActionIndices: const [0, 1, 2],
        processingState: s.track == null
            ? svc.AudioProcessingState.idle
            : s.buffering
            ? svc.AudioProcessingState.buffering
            : svc.AudioProcessingState.ready,
        playing: s.playing,
        updatePosition: player.position.position,
        bufferedPosition: player.position.buffered,
        speed: s.playing ? player.settings.sound.speed : 0,
        shuffleMode: s.shuffle ? svc.AudioServiceShuffleMode.all : svc.AudioServiceShuffleMode.none,
        repeatMode: switch (s.repeat) {
          RepeatMode.off => svc.AudioServiceRepeatMode.none,
          RepeatMode.all => svc.AudioServiceRepeatMode.all,
          RepeatMode.one => svc.AudioServiceRepeatMode.one,
        },
      ),
    );
  }

  @override
  Future<void> play() => player.play();
  @override
  Future<void> pause() => player.pause();
  @override
  Future<void> stop() => player.pause();
  @override
  Future<void> skipToNext() => player.next();
  @override
  Future<void> skipToPrevious() => player.previous();
  @override
  Future<void> seek(Duration position) => player.seek(position);
  @override
  Future<void> fastForward() => player.seekBy(player.settings.get(Settings.seekSec));
  @override
  Future<void> rewind() => player.seekBy(-player.settings.get(Settings.seekSec));
  @override
  Future<void> setShuffleMode(svc.AudioServiceShuffleMode m) async => player.setShuffle(m != svc.AudioServiceShuffleMode.none);
  @override
  Future<void> setRepeatMode(svc.AudioServiceRepeatMode m) async => player.setRepeat(switch (m) {
    svc.AudioServiceRepeatMode.one => RepeatMode.one,
    svc.AudioServiceRepeatMode.none => RepeatMode.off,
    _ => RepeatMode.all,
  });
  @override
  Future<void> skipToQueueItem(int index) async {
    final up = player.queue.upcoming;
    if (index >= 1 && index - 1 < up.length) await player.skipTo(up[index - 1]);
  }

  @override
  Future<dynamic> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == likeAction) {
      final t = player.state.track;
      if (t != null) await library.setLiked(t, !_likedIds.contains(t.id));
    }
    return null;
  }

  // ------------------------------------------------- Android Auto browse

  static const _home = 'home';
  static const _library = 'library';
  static const _recent = 'recent';

  @override
  Future<List<svc.MediaItem>> getChildren(String parentMediaId, [Map<String, dynamic>? options]) async {
    svc.MediaItem folder(String id, String title, {String? subtitle, String? art}) =>
        svc.MediaItem(id: id, title: title, displaySubtitle: subtitle, playable: false, artUri: art == null ? null : Uri.tryParse(art));
    switch (parentMediaId) {
      case svc.AudioService.browsableRootId:
        return [folder(_home, 'Home'), folder(_library, 'Library'), folder(_recent, 'Recent')];
      case _home:
        final m = await mixes.load();
        return [for (final x in m) folder('mix:${x.id}', x.title, subtitle: x.subtitle, art: x.tracks.firstOrNull?.artworkUrl)];
      case _recent:
        return [for (final t in (await library.watchRecentTracks(limit: 100).first)) toMediaItem(t)];
      case _library:
        final pl = await playlists.watchAll().first;
        return [folder('liked', 'Liked songs'), for (final p in pl.take(99)) folder('pl:${p.row.id}', p.row.name, subtitle: '${p.count} songs', art: p.covers.firstOrNull)];
      case 'liked':
        return [for (final t in (await library.watchLiked().first).take(100)) toMediaItem(t)];
    }
    if (parentMediaId.startsWith('mix:')) {
      final m = (await mixes.load()).where((x) => 'mix:${x.id}' == parentMediaId).firstOrNull;
      return [for (final t in m?.tracks.take(100) ?? const <Track>[]) toMediaItem(t)];
    }
    if (parentMediaId.startsWith('pl:')) {
      final items = await playlists.watchItems(parentMediaId.substring(3)).first;
      return [for (final e in items.take(100)) toMediaItem(e.track)];
    }
    return const [];
  }

  @override
  Future<void> playFromMediaId(String mediaId, [Map<String, dynamic>? extras]) async {
    final t = await library.trackById(mediaId);
    if (t != null) await player.playTrack(t);
  }

  @override
  Future<void> playFromSearch(String query, [Map<String, dynamic>? extras]) async {
    if (query.trim().isEmpty) {
      await player.play();
      return;
    }
    final r = await yt.search(query, filter: SearchFilter.songs);
    final t = r.songs.firstOrNull;
    if (t != null) await player.startRadio(t);
  }

  Future<void> close() => _liked.cancel();
}
