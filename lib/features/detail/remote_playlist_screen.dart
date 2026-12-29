import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../common/toast.dart';
import 'detail_common.dart';

/// A YouTube Music playlist. "Save" imports it as your own copy (spec 04 §14).
class RemotePlaylistScreen extends ConsumerWidget {
  const RemotePlaylistScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(remotePlaylistProvider(id));
    final p = async.value;
    if (p == null) return DetailLoading(error: async.error, onRetry: () => ref.invalidate(remotePlaylistProvider(id)));
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final ctx = QueueContext(type: 'ytplaylist', id: p.ref.id, title: p.ref.title);
    final own = ref.watch(playlistsProvider).value?.where((x) => x.row.sourceRef == p.ref.id).firstOrNull;
    return DetailScaffold(
      title: p.ref.title,
      onRefresh: () async => ref.invalidate(remotePlaylistProvider(id)),
      actions: [YIconButton(icon: YIcons.share, label: 'Share', onPressed: () => copyShareLink(p.ref.id))],
      header: CollectionHeader(
        eyebrow: 'Playlist',
        title: p.ref.title,
        artUrl: p.ref.artworkUrl,
        subtitle: p.author,
        stats: collectionStats(p.tracks),
        actions: playActions(
          ref,
          ctx,
          p.tracks,
          extra: [
            YIconButton(
              icon: own != null ? YIcons.liked : YIcons.like,
              label: own != null ? 'Open your copy' : 'Save to library',
              color: own != null ? c.accentText : c.text1,
              onPressed: () async {
                if (own != null) {
                  context.openPlaylist(own.row.id);
                  return;
                }
                final newId = await s.playlists.importRemote(await s.yt.completePlaylist(p));
                showToast('Saved to your playlists', onUndo: () => s.playlists.delete(newId));
              },
            ),
            DownloadAllButton(tracks: p.tracks),
          ],
        ),
      ),
      slivers: [TrackListSliver(tracks: p.tracks, context: ctx)],
    );
  }
}
