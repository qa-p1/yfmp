import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../../engine/recommendations/home_feed.dart';
import '../../engine/recommendations/mixes.dart';
import '../common/art_glow.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../common/toast.dart';
import '../common/track_row.dart';
import '../player/devices_sheet.dart';
import 'setup_cards.dart';

/// Home (spec 03 §5). Cached for instant paint; refreshes when older than
/// 30 minutes; sections hide when empty.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final feed = ref.watch(homeProvider);
    final sync = ref.watch(syncStatusProvider).value;
    final remote = ref.watch(targetDeviceProvider).value != null;
    ref.watch(settingsTickProvider);
    final s = ref.read(servicesProvider);
    final showMixes = s.settings.get(Settings.showMixes);
    final showCharts = s.settings.get(Settings.showCharts);
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final wide = w >= Layout.expandedMin;
    final offline = [...?ref.watch(downloadedTracksProvider).value, ...?ref.watch(localTracksProvider).value]..shuffle(Random(DateTime.now().day));

    Future<void> refresh() async {
      try {
        await ref.read(homeProvider.notifier).refresh();
      } on Object catch (e) {
        if (context.mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(userMessage(e))));
      }
      ref.invalidate(todaysPickProvider);
    }

    final f = feed.value;
    final noFeed = f == null ? feed.hasError : f.isEmpty;
    final slivers = <Widget>[
      const SliverToBoxAdapter(child: SetupCards()),
      const SliverToBoxAdapter(child: Gutter(child: _TodaysPick())),
      const SliverToBoxAdapter(child: _Continue()),
      if (f != null) ...[
        if (f.quickPicks.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Quick picks')),
          ),
          SliverToBoxAdapter(child: _QuickPicks(tracks: f.quickPicks)),
        ],
        if (showMixes) const SliverToBoxAdapter(child: _Mixes()),
        if (showCharts && f.global.isNotEmpty) ..._ranked(context, ref, 'Trending globally', f.global, 'chart:global', eyebrow: 'Daily top music · Global'),
        if (f.newReleases.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Trending albums')),
          ),
          SliverToBoxAdapter(
            child: MediaShelf(items: [for (final a in f.newReleases) AlbumItem(a)], onOpen: context.openItem),
          ),
        ],
        if (showCharts && f.regional.isNotEmpty) ..._ranked(context, ref, 'Top in ${f.regionTitle.isEmpty ? s.region : f.regionTitle}', f.regional, 'chart:region', eyebrow: 'Charts · This week'),
        for (final shelf in f.shelves.where((x) => x.items.isNotEmpty).take(6)) ...[
          SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: shelf.title)),
          ),
          SliverToBoxAdapter(child: _ShelfFor(shelf: shelf)),
        ],
        if (f.moods.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Moods & genres')),
          ),
          SliverToBoxAdapter(child: MoodShelf(moods: f.moods)),
        ],
      ],
      if (feed.isLoading && f == null) const SliverToBoxAdapter(child: Gutter(child: _HomeSkeleton())),
      if (noFeed)
        if (offline.isEmpty && feed.hasError)
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorState(message: userMessage(feed.error!), onRetry: () => ref.invalidate(homeProvider)),
          )
        else ...[
          // Offline or YouTube unreachable: Home still has your music.
          if (feed.hasError)
            SliverToBoxAdapter(
              child: Gutter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(userMessage(feed.error!), style: TypeScale.subhead.copyWith(color: c.text2)),
                    ),
                    YButton(label: 'Try again', kind: YButtonKind.tertiary, compact: true, onPressed: () => ref.invalidate(homeProvider)),
                  ],
                ),
              ),
            ),
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Ready without internet')),
          ),
          SliverToBoxAdapter(
            child: _QuickPicks(tracks: offline, title: 'Ready without internet'),
          ),
        ],
      if (f != null && f.isEmpty && offline.isEmpty && (ref.watch(recentTracksProvider).value?.isEmpty ?? true))
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(icon: YIcons.search, message: 'Search for a song to get started.', actionLabel: 'Search', onAction: () => context.goTab(1)),
        ),
    ];

    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'Listen now',
      onRefresh: refresh,
      actions: [
        if (sync?.enabled ?? false)
          YIconButton(icon: remote ? YIcons.devicesActive : YIcons.devices, label: 'Devices', color: remote ? c.accentText : c.text1, onPressed: () => showDevicesSheet(context)),
        if (wide) YIconButton(icon: YIcons.refresh, label: 'Refresh', onPressed: refresh),
      ],
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(left: 0, right: 0, top: g > 16 ? 0 : 0),
          sliver: SliverMainAxisGroup(slivers: slivers),
        ),
      ],
    );
  }

  List<Widget> _ranked(BuildContext context, WidgetRef ref, String title, List<Track> tracks, String id, {String? eyebrow}) {
    final ctx = QueueContext(type: 'chart', id: id, title: title);
    final cols = MediaQuery.sizeOf(context).width >= Layout.expandedMin ? 2 : 1;
    final s = ref.read(servicesProvider);
    final list = tracks.take(cols == 2 ? 10 : 6).toList();
    final c = context.colors;
    return [
      SliverToBoxAdapter(
        child: Gutter(
          child: SectionHeader(title: title, eyebrow: eyebrow, icon: YIcons.insights),
        ),
      ),
      GutterSliver(
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisExtent: 72, crossAxisSpacing: Space.l, mainAxisSpacing: Space.s),
          itemCount: list.length,
          itemBuilder: (_, i) => Row(
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  '${i + 1}',
                  style: TypeScale.headline.copyWith(color: c.text2, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: TrackRow(
                  track: list[i],
                  card: true,
                  onTap: () => s.player.playContext(ctx, tracks, startIndex: i),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(height: Space.x3),
      Skeleton(width: 140, height: 22),
      SizedBox(height: Space.m),
      SkeletonRows(count: 4),
      SizedBox(height: Space.x3),
      Skeleton(width: 160, height: 22),
      SizedBox(height: Space.m),
      Row(
        children: [
          Skeleton(width: 156, height: 156),
          SizedBox(width: Space.m),
          Skeleton(width: 156, height: 156),
        ],
      ),
    ],
  );
}

class _TodaysPick extends ConsumerWidget {
  const _TodaysPick();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pick = ref.watch(todaysPickProvider).value;
    if (pick == null) return const SizedBox.shrink();
    final s = ref.read(servicesProvider);
    final item = pick.item;
    final saved = switch (item) {
      AlbumItem(:final album) => ref.watch(savedAlbumIdsProvider).value?.contains(album.id) ?? false,
      ArtistItem(:final artist) => ref.watch(followedIdsProvider).value?.contains(artist.id) ?? false,
      TrackItem(:final track) => ref.watch(likedIdsProvider).value?.contains(track.id) ?? false,
      PlaylistItem() => false,
    };
    return Padding(
      padding: const EdgeInsets.only(top: Space.s),
      child: HeroCard(
        item: item,
        why: pick.why,
        saved: saved,
        // A song with no album page plays instead of doing nothing.
        onOpen: () => item is TrackItem && item.track.albumId == null ? playItem(ref, item) : context.openItem(item),
        onPlay: () => playItem(ref, item),
        onQueue: item is TrackItem
            ? () {
                s.player.addToQueue([item.track]);
                showToast('Added to queue');
              }
            : null,
        onSave: item is PlaylistItem
            ? null
            : () => switch (item) {
                AlbumItem(:final album) => s.library.setAlbumSaved(album, !saved),
                ArtistItem(:final artist) => s.library.setArtistFollowed(artist, !saved),
                TrackItem(:final track) => s.library.setLiked(track, !saved),
                PlaylistItem() => null,
              },
        onDismiss: () async {
          await s.mixes.skipTodaysPick(item.id);
          ref.invalidate(todaysPickProvider);
        },
      ),
    );
  }
}

/// Plays any media item from the start.
Future<void> playItem(WidgetRef ref, MediaItem item, {bool shuffle = false}) async {
  final s = ref.read(servicesProvider);
  switch (item) {
    case TrackItem(:final track):
      await s.player.startRadio(track);
    case AlbumItem(:final album):
      final a = await ref.read(albumProvider(album.id).future);
      await s.player.playContext(
        QueueContext(type: 'album', id: album.id, title: album.title),
        a.tracks,
        shuffle: shuffle,
      );
    case PlaylistItem(:final playlist):
      final p = await ref.read(remotePlaylistProvider(playlist.id).future);
      await s.player.playContext(
        QueueContext(type: 'ytplaylist', id: playlist.id, title: playlist.title),
        p.tracks,
        shuffle: shuffle,
      );
    case ArtistItem(:final artist):
      final a = await ref.read(artistProvider(artist.id).future);
      await s.player.playContext(
        QueueContext(type: 'artist', id: artist.id, title: artist.name),
        a.topSongs,
        shuffle: shuffle,
      );
  }
}

/// Continue: last played collections and songs (2×3 / 2×4).
class _Continue extends ConsumerWidget {
  const _Continue();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentTracksProvider).value ?? const <Track>[];
    if (recent.isEmpty) return const SizedBox.shrink();
    final wide = MediaQuery.sizeOf(context).width >= Layout.expandedMin;
    final s = ref.read(servicesProvider);
    final seenAlbums = <String>{};
    final items = <Widget>[];
    for (final t in recent) {
      if (items.length >= (wide ? 8 : 6)) break;
      // Several recent songs from one album collapse into the album tile;
      // a lone song stays a song. (Marking the album seen before checking
      // the count used to drop lone songs and left Continue empty.)
      if (t.albumId != null && !t.isLocal && !seenAlbums.contains(t.albumId) && recent.where((x) => x.albumId == t.albumId).length > 1) {
        seenAlbums.add(t.albumId!);
        items.add(
          QuickTile(
            title: t.albumTitle ?? t.title,
            art: t.artworkUrl,
            onTap: () => context.openAlbum(t.albumId!),
            onPlay: () => playItem(ref, AlbumItem(AlbumRef(id: t.albumId!, title: t.albumTitle ?? t.title))),
          ),
        );
      } else if (t.albumId == null || !seenAlbums.contains(t.albumId)) {
        items.add(
          QuickTile(
            title: t.title,
            art: t.artworkUrl,
            onTap: () => s.player.playTrack(
              t,
              context: const QueueContext(type: 'history', id: 'recent', title: 'Recently played'),
              around: recent,
            ),
            onPlay: () => s.player.playTrack(t),
            onMenu: (at) => showTrackMenu(context, ref, t, at: at),
          ),
        );
      }
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return Gutter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Continue'),
          QuickGrid(columns: wide ? 4 : 2, children: items),
        ],
      ),
    );
  }
}

/// Horizontally paged grid of songs: 4 rows (compact) / 3 columns of 4.
class _QuickPicks extends ConsumerWidget {
  const _QuickPicks({required this.tracks, this.title = 'Quick picks'});
  final List<Track> tracks;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cols = MediaQuery.sizeOf(context).width >= Layout.expandedMin ? 2 : 1;
    final list = tracks.take(cols == 2 ? 8 : 5).toList();
    final s = ref.read(servicesProvider);
    final ctx = QueueContext(type: 'mix', id: 'quick-picks', title: title);
    return Gutter(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisExtent: 72, crossAxisSpacing: Space.l, mainAxisSpacing: Space.s),
        itemCount: list.length,
        itemBuilder: (_, i) => TrackRow(
          track: list[i],
          card: true,
          onTap: () => s.player.playContext(ctx, tracks, startIndex: i),
        ),
      ),
    );
  }
}

class _Mixes extends ConsumerWidget {
  const _Mixes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mixes = ref.watch(mixesProvider).value ?? const <Mix>[];
    if (mixes.isEmpty) return const SizedBox.shrink();
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gutter(child: SectionHeader(title: 'Your mixes')),
        ShelfRow(
          height: shelfHeight(context),
          padding: EdgeInsets.symmetric(horizontal: g),
          itemCount: mixes.length,
          itemBuilder: (_, i) => MixTile(mix: mixes[i]),
        ),
      ],
    );
  }
}

/// 2×2 collage with the mix name on a tinted band (spec 03 §5.6).
class MixTile extends ConsumerWidget {
  const MixTile({required this.mix, super.key});
  final Mix mix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = tileSize(context);
    final covers = mix.tracks.map((t) => t.artworkUrl).whereType<String>().toSet().take(4).toList();
    return MediaTile(
      size: size,
      item: PlaylistItem(PlaylistRef(id: mix.id, title: mix.title, subtitle: mix.subtitle, artworkUrl: covers.firstOrNull)),
      onTap: () => context.openMix(mix.id),
      artOverride: CoverCollage(urls: covers, size: size),
    );
  }
}

class _ShelfFor extends ConsumerWidget {
  const _ShelfFor({required this.shelf});
  final Shelf shelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(servicesProvider);
    final tracks = [
      for (final i in shelf.items)
        if (i is TrackItem) i.track,
    ];
    return MediaShelf(
      items: shelf.items,
      onOpen: (i) {
        if (i is TrackItem) {
          unawaited(
            s.player.playContext(
              QueueContext(type: 'mix', id: shelf.key ?? shelf.title, title: shelf.title),
              tracks,
              startIndex: tracks.indexOf(i.track),
            ),
          );
        } else {
          context.openItem(i);
        }
      },
    );
  }
}

/// Coloured mood tiles; YouTube's colour darkened until text passes 4.5:1.
class MoodShelf extends StatelessWidget {
  const MoodShelf({required this.moods, super.key});
  final List<MoodCategory> moods;

  @override
  Widget build(BuildContext context) {
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return ShelfRow(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: g),
      spacing: Space.s,
      itemCount: moods.length,
      itemBuilder: (_, i) => MoodTile(mood: moods[i]),
    );
  }
}

class MoodTile extends StatelessWidget {
  const MoodTile({required this.mood, this.width = 168, super.key});
  final MoodCategory mood;
  final double width;

  static Color tileColor(MoodCategory m, Color fallback) {
    var col = m.colorArgb == null ? fallback : Color(m.colorArgb!);
    var hsl = HSLColor.fromColor(col);
    while (hsl.lightness > 0.08 && (Colors.white.computeLuminance() + 0.05) / (hsl.toColor().computeLuminance() + 0.05) < 4.5) {
      hsl = hsl.withLightness(hsl.lightness - 0.04);
    }
    col = hsl.toColor();
    return col;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // A dark bordered card with the mood's colour as a stripe and a soft
    // corner, instead of a full saturated block (ANM style).
    final hue = mood.colorArgb == null ? c.accent : Color(mood.colorArgb!);
    return SizedBox(
      width: width,
      child: Material(
        color: c.surface1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.openMood(mood),
          child: Row(
            children: [
              Container(width: 5, color: hue),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      mood.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.copyWith(color: c.text1),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: Space.l),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: hue, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Exposed for tests: the feed sections Home shows, in order.
List<String> homeSectionOrder(HomeFeed f, {required bool hasPick, required bool hasHistory, required bool mixes, required bool charts}) => [
  if (hasPick) "Today's pick",
  if (hasHistory) 'Continue',
  if (f.quickPicks.isNotEmpty) 'Quick picks',
  if (mixes) 'Your mixes',
  if (charts && f.global.isNotEmpty) 'Trending globally',
  if (f.newReleases.isNotEmpty) 'Trending albums',
  if (charts && f.regional.isNotEmpty) 'Top in region',
  if (f.moods.isNotEmpty) 'Moods & genres',
];
