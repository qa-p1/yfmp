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
import '../../core/widgets/rise_in.dart';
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
import 'home_cards.dart';
import 'now_playing_strip.dart';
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
    final wide = w >= Layout.expandedMin;
    final offline = [...?ref.watch(downloadedTracksProvider).value, ...?ref.watch(localTracksProvider).value]..shuffle(Random(DateTime.now().day));

    Future<void> refresh() async {
      try {
        await ref.read(homeProvider.notifier).refresh();
      } on Object catch (e) {
        showToast(userMessage(e));
      }
      ref.invalidate(todaysPickProvider);
    }

    final f = feed.value;
    final noFeed = f == null ? feed.hasError : f.isEmpty;
    final slivers = <Widget>[
      const SliverToBoxAdapter(child: SetupCards()),
      SliverToBoxAdapter(child: _Hero(mixes: showMixes)),
      if (f != null) ...[
        if (f.quickPicks.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Quick picks')),
          ),
          SliverToBoxAdapter(
            child: TrackColumns(
              tracks: f.quickPicks.take(12).toList(),
              context_: const QueueContext(type: 'mix', id: 'quick-picks', title: 'Quick picks'),
            ),
          ),
        ],
      ],
      const SliverToBoxAdapter(child: _Continue()),
      if (f != null) ...[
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
          child: EmptyState(
            icon: YIcons.search,
            title: 'Start with a song',
            message: 'Search for something you love and the app learns from it.',
            actionLabel: 'Search',
            onAction: () => context.goTab(1),
          ),
        ),
    ];

    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'Listen now',
      collapsedTitle: nowPlayingStripFor(ref),
      onRefresh: refresh,
      actions: [
        if (sync?.enabled ?? false)
          YIconButton(icon: remote ? YIcons.devicesActive : YIcons.devices, label: 'Devices', color: remote ? c.accentText : c.text1, onPressed: () => showDevicesSheet(context)),
        if (wide) YIconButton(icon: YIcons.refresh, label: 'Refresh', onPressed: refresh),
      ],
      slivers: [
        // Sections cascade in once when the feed first lands.
        RiseScope(
          key: ValueKey(f != null),
          child: SliverMainAxisGroup(
            slivers: [
              for (final (i, x) in slivers.indexed)
                if (x is SliverToBoxAdapter && x.child != null)
                  SliverToBoxAdapter(
                    child: RiseIn(index: i, child: x.child!),
                  )
                else
                  x,
            ],
          ),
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

/// The big swipeable cards at the top: Today's pick, then your mixes.
class _Hero extends ConsumerWidget {
  const _Hero({required this.mixes});
  final bool mixes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pick = ref.watch(todaysPickProvider).value;
    final all = mixes ? ref.watch(mixesProvider).value ?? const <Mix>[] : const <Mix>[];
    final s = ref.read(servicesProvider);
    final entries = <HeroEntry>[
      if (pick != null)
        HeroEntry(
          kick: "Today's pick",
          title: pick.item.title,
          why: pick.why,
          art: (size) => ArtworkImage(url: pick.item.artworkUrl, size: size, radius: 0),
          // A song with no album page plays instead of doing nothing.
          onOpen: () => pick.item is TrackItem && (pick.item as TrackItem).track.albumId == null ? unawaited(playItem(ref, pick.item)) : context.openItem(pick.item),
          onPlay: () => playItem(ref, pick.item),
          onMenu: itemMenu(context, ref, pick.item),
          onDismiss: () async {
            await s.mixes.skipTodaysPick(pick.item.id);
            ref.invalidate(todaysPickProvider);
          },
        ),
      for (final m in all)
        HeroEntry(
          kick: 'Made for you',
          title: m.title,
          why: m.subtitle,
          art: (size) => CoverCollage(urls: [for (final t in m.tracks) t.artworkUrl], size: size, radius: 0),
          onOpen: () => context.openMix(m.id),
          onPlay: () => s.player.playContext(QueueContext(type: 'mix', id: m.id, title: m.title), m.tracks),
        ),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Space.s),
      child: HeroCarousel(entries: entries),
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

/// Jump back in: recent albums and songs as a sideways row of tiles.
class _Continue extends ConsumerWidget {
  const _Continue();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentTracksProvider).value ?? const <Track>[];
    if (recent.isEmpty) return const SizedBox.shrink();
    final s = ref.read(servicesProvider);
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    final seenAlbums = <String>{};
    final items = <Widget>[];
    for (final t in recent) {
      if (items.length >= 10) break;
      // Several recent songs from one album collapse into the album tile;
      // a lone song stays a song. (Marking the album seen before checking
      // the count used to drop lone songs and left the row empty.)
      if (t.albumId != null && !t.isLocal && !seenAlbums.contains(t.albumId) && recent.where((x) => x.albumId == t.albumId).length > 1) {
        seenAlbums.add(t.albumId!);
        final album = AlbumItem(AlbumRef(id: t.albumId!, title: t.albumTitle ?? t.title, artworkUrl: t.artworkUrl));
        items.add(
          JumpTile(
            title: t.albumTitle ?? t.title,
            subtitle: 'Album · ${t.artistLine}',
            art: t.artworkUrl,
            onTap: () => context.openAlbum(t.albumId!),
            onMenu: itemMenu(context, ref, album),
          ),
        );
      } else if (t.albumId == null || !seenAlbums.contains(t.albumId)) {
        items.add(
          JumpTile(
            title: t.title,
            subtitle: t.artistLine,
            art: t.artworkUrl,
            onTap: () => s.player.playTrack(
              t,
              context: const QueueContext(type: 'history', id: 'recent', title: 'Recently played'),
              around: recent,
            ),
            onMenu: (at) => showTrackMenu(context, ref, t, at: at),
          ),
        );
      }
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gutter(child: SectionHeader(title: 'Jump back in')),
        ShelfRow(
          height: JumpTile.size + Space.s + 40,
          padding: EdgeInsets.symmetric(horizontal: g),
          spacing: 14,
          itemCount: items.length,
          itemBuilder: (_, i) => items[i],
        ),
      ],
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
      artOverride: CoverCollage(urls: covers, size: size, radius: Radii.artLarge),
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
    // A block of the mood's own colour (darkened until white text reads),
    // with a soft light disc in the corner and the name set bold.
    final fill = tileColor(mood, c.accent);
    return SizedBox(
      width: width,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.openMood(mood),
          child: Stack(
            children: [
              Positioned(
                right: -22,
                bottom: -30,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
                ),
              ),
              Positioned(
                left: Space.l,
                right: Space.xl,
                bottom: Space.m,
                child: Text(
                  mood.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.headline.copyWith(color: Colors.white, fontWeight: FontWeight.w800, height: 1.15),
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
  if (hasPick || mixes) 'For you',
  if (f.quickPicks.isNotEmpty) 'Quick picks',
  if (hasHistory) 'Jump back in',
  if (charts && f.global.isNotEmpty) 'Trending globally',
  if (f.newReleases.isNotEmpty) 'Trending albums',
  if (charts && f.regional.isNotEmpty) 'Top in region',
  if (f.moods.isNotEmpty) 'Moods & genres',
];
