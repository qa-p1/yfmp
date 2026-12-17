import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../common/track_row.dart';
import '../home/home_page.dart' show playItem;
import 'detail_common.dart';

class ArtistScreen extends ConsumerStatefulWidget {
  const ArtistScreen({required this.id, super.key});
  final String id;

  @override
  ConsumerState<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends ConsumerState<ArtistScreen> {
  bool _allSongs = false;
  bool _bio = false;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(artistProvider(widget.id));
    final page = async.value;
    if (page == null) return DetailLoading(error: async.error, onRetry: () => ref.invalidate(artistProvider(widget.id)));
    final c = context.colors;
    final a = page.summary;
    final s = ref.read(servicesProvider);
    final following = ref.watch(followedIdsProvider).value?.contains(a.id) ?? false;
    final ctx = QueueContext(type: 'artist', id: a.id, title: a.name);
    final w = MediaQuery.sizeOf(context).width;
    final artSize = w >= Layout.expandedMin ? 220.0 : 180.0;
    final songs = _allSongs ? page.topSongs : page.topSongs.take(5).toList();
    final library = <Track>[...?ref.watch(likedTracksProvider).value?.where((t) => t.artists.any((x) => x.id == a.id))];

    return DetailScaffold(
      title: a.name,
      onRefresh: () async => ref.invalidate(artistProvider(widget.id)),
      actions: [YIconButton(icon: YIcons.more, label: 'More', onPressed: () => showArtistMenu(context, ref, a))],
      header: CollectionHeader(
        eyebrow: 'Artist',
        title: a.name,
        artUrl: a.thumbnailUrl,
        art: ArtworkImage(url: a.thumbnailUrl, size: artSize, circle: true),
        stats: a.subtitle,
        actions: [
          YButton(label: 'Play', icon: YIcons.play, onPressed: page.topSongs.isEmpty ? null : () => s.player.playContext(ctx, page.topSongs)),
          YButton(label: 'Radio', icon: YIcons.radio, kind: YButtonKind.secondary, onPressed: page.topSongs.isEmpty ? null : () => s.player.startRadio(page.topSongs.first)),
          DownloadAllButton(tracks: page.topSongs),
          YButton(
            label: following ? 'Following' : 'Follow',
            kind: following ? YButtonKind.secondary : YButtonKind.tertiary,
            icon: following ? YIcons.check : YIcons.add,
            onPressed: () => s.library.setArtistFollowed(a, !following),
          ),
        ],
      ),
      slivers: [
        if (latestRelease([...page.albums, ...page.singles]) case final latest?)
          SliverToBoxAdapter(
            child: Gutter(child: _LatestRelease(album: latest)),
          ),
        if (page.topSongs.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(
              child: SectionHeader(title: 'Top songs', top: Space.l),
            ),
          ),
          TrackListSliver(tracks: songs, context: ctx, tools: false),
          if (page.topSongs.length > 5)
            SliverToBoxAdapter(
              child: Gutter(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: YButton(label: _allSongs ? 'Show less' : 'Show all', kind: YButtonKind.tertiary, compact: true, onPressed: () => setState(() => _allSongs = !_allSongs)),
                ),
              ),
            ),
        ],
        if (library.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'In your library')),
          ),
          SliverToBoxAdapter(
            child: Gutter(
              child: Column(
                children: [
                  for (final t in library.take(5))
                    TrackRow(
                      track: t,
                      onTap: () => s.player.playContext(
                        QueueContext(type: 'liked', id: 'artist:${a.id}', title: a.name),
                        library,
                        startIndex: library.indexOf(t),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        _shelf(context, 'Albums', [for (final x in page.albums) AlbumItem(x)]),
        _shelf(context, 'Singles & EPs', [for (final x in page.singles) AlbumItem(x)]),
        _shelf(context, 'Fans also like', [for (final x in page.related) ArtistItem(x)]),
        if (page.description != null && page.description!.isNotEmpty)
          SliverToBoxAdapter(
            child: Gutter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'About'),
                  GestureDetector(
                    onTap: () => setState(() => _bio = !_bio),
                    child: Text(
                      page.description!,
                      maxLines: _bio ? null : 4,
                      overflow: _bio ? null : TextOverflow.ellipsis,
                      style: TypeScale.body.copyWith(color: c.text2),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _shelf(BuildContext context, String title, List<MediaItem> items) {
    if (items.isEmpty) return const SliverToBoxAdapter();
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gutter(child: SectionHeader(title: title)),
          MediaShelf(items: items, onOpen: context.openItem),
        ],
      ),
    );
  }
}

/// Newest release with a known year; YouTube lists each shelf newest first,
/// so ties keep the earlier entry. Null when no release has a year.
AlbumRef? latestRelease(List<AlbumRef> releases) {
  AlbumRef? best;
  for (final a in releases) {
    if (a.year == null) continue;
    if (best == null || a.year! > best.year!) best = a;
  }
  return best;
}

class _LatestRelease extends ConsumerWidget {
  const _LatestRelease({required this.album});
  final AlbumRef album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: Space.l),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Material(
          color: c.surface1,
          borderRadius: BorderRadius.circular(Radii.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.card),
            onTap: () => context.openAlbum(album.id),
            onSecondaryTapDown: (d) => showItemMenu(context, ref, AlbumItem(album), at: d.globalPosition),
            onLongPress: () => showItemMenu(context, ref, AlbumItem(album)),
            child: Padding(
              padding: const EdgeInsets.all(Space.m),
              child: Row(
                children: [
                  ArtworkImage(url: album.artworkUrl, size: 88, radius: Radii.art),
                  const SizedBox(width: Space.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('LATEST RELEASE', style: TypeScale.micro.copyWith(color: c.accentText, letterSpacing: 0.8)),
                        const SizedBox(height: Space.xs),
                        Text(
                          album.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TypeScale.headline.copyWith(color: c.text1),
                        ),
                        Text('${album.kind.label} · ${album.year}', style: TypeScale.subhead.copyWith(color: c.text2)),
                      ],
                    ),
                  ),
                  YIconButton(icon: YIcons.playCircle, label: 'Play ${album.title}', size: 32, color: c.accentText, onPressed: () => playItem(ref, AlbumItem(album))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
