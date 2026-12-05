import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/errors/messages.dart';
import '../../core/utils/links.dart';
import '../../engine/audio/queue.dart';
import 'toast.dart';

/// Acts on a parsed link: songs start playing (with their radio), the rest
/// open their page. Used by search paste, deep links and the palette.
Future<void> openLink(BuildContext context, WidgetRef ref, LinkTarget t) async {
  final s = ref.read(servicesProvider);
  final router = GoRouter.of(context);
  final path = router.routerDelegate.currentConfiguration.uri.path;
  final seg = path.split('/').where((x) => x.isNotEmpty).firstOrNull;
  final branch = const {'home', 'search', 'library', 'you'}.contains(seg) ? seg : 'home';
  switch (t) {
    case SongLink(:final videoId, :final playlistId):
      try {
        final tracks = playlistId != null && !playlistId.startsWith('RD') ? await s.yt.playlistQueue(playlistId) : await s.yt.radio(videoId);
        if (tracks.isEmpty) throw StateError('empty');
        final start = tracks.indexWhere((x) => x.id == 'yt:$videoId');
        await s.player.playContext(
          QueueContext(type: playlistId != null ? 'ytplaylist' : 'radio', id: playlistId ?? 'yt:$videoId', title: tracks[start < 0 ? 0 : start].title),
          tracks,
          startIndex: start < 0 ? 0 : start,
        );
      } on Object catch (e) {
        showToast(userMessage(e));
      }
    case PlaylistLink(:final playlistId):
      await router.push('/$branch/ytplaylist/${Uri.encodeComponent('ytpl:$playlistId')}');
    case AlbumLink(:final browseId):
      await router.push('/$branch/album/${Uri.encodeComponent('yt:$browseId')}');
    case ArtistLink(:final channelId):
      await router.push('/$branch/artist/${Uri.encodeComponent('yt:$channelId')}');
    case PairLink(:final raw):
      await router.push('/you/sync-setup', extra: raw);
  }
}
