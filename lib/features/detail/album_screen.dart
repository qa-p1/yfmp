import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import 'detail_common.dart';

class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(albumProvider(id));
    final album = async.value;
    if (album == null) return DetailLoading(error: async.error, onRetry: () => ref.invalidate(albumProvider(id)));
    final c = context.colors;
    final a = album.ref;
    final saved = ref.watch(savedAlbumIdsProvider).value?.contains(a.id) ?? false;
    final s = ref.read(servicesProvider);
    final ctx = QueueContext(type: 'album', id: a.id, title: a.title);
    final firstArtist = a.artists.where((x) => x.id != null).firstOrNull;
    return DetailScaffold(
      title: a.title,
      onRefresh: () async => ref.invalidate(albumProvider(id)),
      actions: [YIconButton(icon: YIcons.more, label: 'More', onPressed: () => showAlbumMenu(context, ref, a))],
      header: CollectionHeader(
        eyebrow: a.kind.label,
        title: a.title,
        artUrl: a.artworkUrl,
        subtitle: a.artistLine,
        onSubtitle: firstArtist == null ? null : () => context.openArtist(firstArtist.id!),
        stats: collectionStats(album.tracks, year: a.year),
        description: album.description,
        actions: playActions(
          ref,
          ctx,
          album.tracks,
          extra: [
            YIconButton(
              icon: saved ? YIcons.liked : YIcons.like,
              label: saved ? 'Remove from library' : 'Save to library',
              color: saved ? c.accentText : c.text1,
              onPressed: () => s.library.setAlbumSaved(a, !saved, trackCount: album.tracks.length),
            ),
            DownloadAllButton(tracks: album.tracks),
            YIconButton(icon: YIcons.addToPlaylist, label: 'Add to playlist', onPressed: () => showAddToPlaylist(context, ref, album.tracks)),
          ],
        ),
      ),
      slivers: [
        TrackListSliver(tracks: album.tracks, context: ctx, numbered: true, showArt: false, groupDiscs: true),
        if (firstArtist != null) _MoreBy(artistId: firstArtist.id!, artistName: firstArtist.name, exclude: a.id),
      ],
    );
  }
}

class _MoreBy extends ConsumerWidget {
  const _MoreBy({required this.artistId, required this.artistName, required this.exclude});
  final String artistId;
  final String artistName;
  final String exclude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(artistProvider(artistId)).value;
    final more = [...?page?.albums, ...?page?.singles].where((x) => x.id != exclude).take(12).toList();
    if (more.isEmpty) return const SliverToBoxAdapter();
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gutter(
            child: SectionHeader(title: 'More by $artistName', onSeeAll: () => context.openArtist(artistId)),
          ),
          MediaShelf(items: [for (final a in more) AlbumItem(a)], onOpen: context.openItem),
          const SizedBox(height: Space.l),
        ],
      ),
    );
  }
}
