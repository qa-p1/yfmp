import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/fade.dart';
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
    final songs = _allSongs ? page.topSongs : page.topSongs.take(5).toList();
    final library = <Track>[...?ref.watch(likedTracksProvider).value?.where((t) => t.artists.any((x) => x.id == a.id))];
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);

    return DetailScaffold(
      title: a.name,
      onRefresh: () async => ref.invalidate(artistProvider(widget.id)),
      actions: [YIconButton(icon: YIcons.more, label: 'More', onPressed: () => showArtistMenu(context, ref, a))],
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ArtistHero(name: a.name, photoUrl: a.thumbnailUrl, subtitle: a.subtitle),
          Padding(
            padding: EdgeInsets.fromLTRB(g, Space.l, g, 0),
            child: Wrap(
              spacing: Space.s,
              runSpacing: Space.s,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                YButton(label: 'Play', icon: YIcons.play, onPressed: page.topSongs.isEmpty ? null : () => s.player.playContext(ctx, page.topSongs)),
                YButton(
                  label: following ? 'Following' : 'Follow',
                  kind: YButtonKind.secondary,
                  icon: following ? YIcons.check : YIcons.add,
                  onPressed: () => s.library.setArtistFollowed(a, !following),
                ),
                YIconButton(icon: YIcons.radio, label: 'Artist radio', onPressed: page.topSongs.isEmpty ? null : () => s.player.startRadio(page.topSongs.first)),
                DownloadAllButton(tracks: page.topSongs),
              ],
            ),
          ),
        ],
      ),
      slivers: [
        if (page.topSongs.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(
              child: SectionHeader(title: 'Popular', top: Space.xl),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: g - Space.s),
            sliver: SliverList.builder(
              itemCount: songs.length,
              itemBuilder: (_, i) => RankedTrackRow(
                rank: i + 1,
                track: songs[i],
                onTap: () => s.player.playContext(ctx, page.topSongs, startIndex: i),
              ),
            ),
          ),
          if (page.topSongs.length > 5)
            SliverToBoxAdapter(
              child: Gutter(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: YButton(
                    label: _allSongs ? 'Show less' : 'Show all ${page.topSongs.length}',
                    kind: YButtonKind.tertiary,
                    compact: true,
                    onPressed: () => setState(() => _allSongs = !_allSongs),
                  ),
                ),
              ),
            ),
        ],
        if (latestRelease([...page.albums, ...page.singles]) case final latest?)
          SliverToBoxAdapter(
            child: Gutter(child: _LatestRelease(album: latest)),
          ),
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
                      inset: false,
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

/// Height of the artist photo at the top of the page for a screen [width].
double artistHeroHeight(double width) => width >= Layout.compactMax ? 380 : (width * 1.02).clamp(320, 440);

/// The artist's photo edge to edge, melting into the page, with the name
/// set large over its lower part. The photo drifts up slower than the page.
class ArtistHero extends StatelessWidget {
  const ArtistHero({required this.name, this.photoUrl, this.subtitle, super.key});
  final String name;
  final String? photoUrl;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final h = artistHeroHeight(w);
    final g = Layout.gutter(w);
    final nameSize = w < 360 ? 38.0 : 46.0;
    return SizedBox(
      height: h,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: LayoutBuilder(
              builder: (_, box) {
                final side = math.max(box.maxWidth, h);
                // Artist photos are square with the face in the upper half, so a
                // wide window keeps the top of the picture.
                return OverflowBox(
                  maxWidth: side,
                  maxHeight: side,
                  alignment: const Alignment(0, -0.7),
                  child: ArtworkImage(url: photoUrl, size: side, radius: 0),
                );
              },
            ),
          ),
          // Shade at the top so the back button reads on bright photos.
          const Positioned(left: 0, right: 0, top: 0, height: 130, child: SoftFade(color: Color(0xFF000000), maxAlpha: 0.45, reverse: true)),
          Positioned(
            left: 0,
            right: 0,
            // One pixel over the edge, so no line of the photo shows below it.
            bottom: -1,
            height: h * 0.62,
            child: SoftFade(color: c.bg),
          ),
          Positioned(
            left: g,
            right: g,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.display.copyWith(fontSize: nameSize, height: 1.02, letterSpacing: -nameSize * 0.03, color: c.text1),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: Space.xs),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.subhead.weight(600).copyWith(color: c.text2),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A Popular song: its rank, then the usual song row.
class RankedTrackRow extends StatelessWidget {
  const RankedTrackRow({required this.rank, required this.track, required this.onTap, super.key});
  final int rank;
  final Track track;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            '$rank',
            textAlign: TextAlign.center,
            style: TypeScale.headline.weight(700).copyWith(color: c.text3, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        Expanded(
          child: TrackRow(track: track, inset: false, onTap: onTap),
        ),
      ],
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
                        Text('${album.kind.label}, ${album.year}', style: TypeScale.subhead.copyWith(color: c.text2)),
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
