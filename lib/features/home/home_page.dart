import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/rise_in.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../../engine/recommendations/home_order.dart';
import '../../engine/recommendations/mixes.dart';
import '../../engine/youtube/regions.dart';
import '../common/art_glow.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../common/toast.dart';
import '../common/track_row.dart';
import '../player/devices_sheet.dart';
import 'home_cards.dart';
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
      ref.invalidate(todaysPicksProvider);
      ref.invalidate(personalHomeProvider);
    }

    final f = feed.value;
    final noFeed = f == null ? feed.hasError : f.isEmpty;
    final personal = ref.watch(personalHomeProvider).value;
    final usage = ref.watch(homeUsageProvider).value ?? const HomeUsage();
    final allMixes = showMixes ? ref.watch(mixesProvider).value ?? const <Mix>[] : const <Mix>[];
    final forgotten = allMixes.where((m) => m.id == 'forgotten').firstOrNull;
    final recent = ref.watch(recentTracksProvider).value ?? const <Track>[];
    final knowsYou =
        recent.isNotEmpty ||
        (ref.watch(likedIdsProvider).value?.isNotEmpty ?? false) ||
        (ref.watch(followedIdsProvider).value?.isNotEmpty ?? false) ||
        (personal?.newReleases.isNotEmpty ?? false) ||
        (personal?.becauseTracks.isNotEmpty ?? false);
    // Layout B: what you know first, then new music, each saying why.
    final sections = <String, Widget>{
      if (f != null && f.quickPicks.isNotEmpty)
        'quick': Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gutter(
              child: SectionHeader(title: 'Quick picks', subtitle: 'Songs like what you play, ranked by your taste'),
            ),
            TrackColumns(
              tracks: f.quickPicks.take(12).toList(),
              context_: const QueueContext(type: 'mix', id: 'quick-picks', title: 'Quick picks'),
            ),
          ],
        ),
      if (recent.isNotEmpty) 'jump': const _Continue(),
      if (personal != null && personal.newReleases.isNotEmpty)
        'new': Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gutter(
              child: SectionHeader(title: 'New from your artists', subtitle: 'Latest songs and albums from artists you follow or play'),
            ),
            MediaShelf(items: [for (final a in personal.newReleases) AlbumItem(a)], onOpen: context.openItem),
          ],
        ),
      if (personal != null && personal.becauseArtist != null && personal.becauseTracks.length >= 4)
        'because': Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gutter(
              child: SectionHeader(title: 'Because you play ${personal.becauseArtist}', subtitle: 'Songs like theirs you haven’t heard here'),
            ),
            TrackColumns(
              tracks: personal.becauseTracks,
              context_: QueueContext(type: 'mix', id: 'because', title: 'Because you play ${personal.becauseArtist}'),
            ),
          ],
        ),
      if (personal != null && personal.likeArtists.length >= 4)
        'artists': Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gutter(
              child: SectionHeader(title: 'Artists you might like', subtitle: 'Fans of your artists also play these'),
            ),
            MediaShelf(items: [for (final a in personal.likeArtists) ArtistItem(a)], onOpen: context.openItem),
          ],
        ),
      if (forgotten != null && forgotten.tracks.length >= 4)
        'forgotten': Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gutter(
              child: SectionHeader(title: 'Forgotten favourites', subtitle: 'Songs you loved and haven’t played in a while'),
            ),
            TrackColumns(
              tracks: forgotten.tracks.take(12).toList(),
              context_: QueueContext(type: 'mix', id: forgotten.id, title: forgotten.title),
            ),
          ],
        ),
    };
    final order = orderHomeSections(sections.keys.toList(), usage, nowMs: DateTime.now().millisecondsSinceEpoch);
    final slivers = <Widget>[
      const SliverToBoxAdapter(child: SetupCards()),
      SliverToBoxAdapter(child: _Hero(mixes: showMixes)),
      // Nothing to go on yet (no plays, likes or artists): a way in, and
      // the only place charts still show on Home.
      if (f != null && !knowsYou) ...[
        if (f.popularArtists.isNotEmpty)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gutter(
                  child: SectionHeader(title: 'Start with artists you like', subtitle: 'Follow a few and Home fills with music picked for you'),
                ),
                MediaShelf(items: [for (final a in f.popularArtists.take(16)) ArtistItem(a)], onOpen: context.openItem),
              ],
            ),
          ),
        if (showCharts && f.regional.isNotEmpty) ..._ranked(context, ref, 'Popular right now in ${chartRegions[s.region] ?? s.region}', f.regional, 'chart:region'),
      ],
      for (final id in order.visible)
        SliverToBoxAdapter(
          child: _Tracked(id: id, child: sections[id]!),
        ),
      if (order.hidden.isNotEmpty)
        SliverToBoxAdapter(
          child: _MoreSections(
            children: [for (final id in order.hidden) _Tracked(id: id, child: sections[id]!)],
          ),
        ),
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

/// The big swipeable cards at the top: Today's pick (flip through the
/// day's picks with the arrows), your mixes, your liked songs and a radio
/// of the artist you play most.
class _Hero extends ConsumerStatefulWidget {
  const _Hero({required this.mixes});
  final bool mixes;

  @override
  ConsumerState<_Hero> createState() => _HeroState();
}

class _HeroState extends ConsumerState<_Hero> {
  int _pick = 0;

  @override
  Widget build(BuildContext context) {
    final picks = ref.watch(todaysPicksProvider).value ?? const <TodaysPick>[];
    final all = widget.mixes ? ref.watch(mixesProvider).value ?? const <Mix>[] : const <Mix>[];
    final liked = ref.watch(likedTracksProvider).value ?? const <Track>[];
    final recent = ref.watch(recentTracksProvider).value ?? const <Track>[];
    final s = ref.read(servicesProvider);
    final i = picks.isEmpty ? 0 : _pick.clamp(0, picks.length - 1);
    final pick = picks.isEmpty ? null : picks[i];
    final top = topRecentArtist(recent);
    final entries = <HeroEntry>[
      if (pick != null)
        HeroEntry(
          id: 'pick:${pick.item.id}',
          kick: picks.length > 1 ? "Today's pick · ${i + 1} of ${picks.length}" : "Today's pick",
          title: pick.item.title,
          why: pick.why,
          art: (size) => ArtworkImage(url: pick.item.artworkUrl, size: size, radius: 0),
          // A song with no album page plays instead of doing nothing.
          onOpen: () => pick.item is TrackItem && (pick.item as TrackItem).track.albumId == null ? unawaited(playItem(ref, pick.item)) : context.openItem(pick.item),
          onPlay: () => playItem(ref, pick.item),
          onMenu: itemMenu(context, ref, pick.item),
          onPrev: picks.length < 2 ? null : () => setState(() => _pick = (i - 1 + picks.length) % picks.length),
          onNext: picks.length < 2 ? null : () => setState(() => _pick = (i + 1) % picks.length),
        ),
      for (final m in all.where((m) => m.id != 'forgotten'))
        HeroEntry(
          kick: 'Made for you',
          title: m.title,
          why: m.subtitle,
          art: (size) => CoverCollage(urls: [for (final t in m.tracks) t.artworkUrl], size: size, radius: 0),
          onOpen: () => context.openMix(m.id),
          onPlay: () => s.player.playContext(QueueContext(type: 'mix', id: m.id, title: m.title), m.tracks),
        ),
      if (top != null)
        HeroEntry(
          kick: 'Radio',
          title: '${top.artist.name} radio',
          why: 'Songs like the ${top.artist.name} you play',
          art: (size) => ArtworkImage(url: top.track.artworkUrl, size: size, radius: 0),
          onOpen: () => top.artist.id == null ? unawaited(s.player.startRadio(top.track)) : context.openArtist(top.artist.id!),
          onPlay: () => s.player.startRadio(top.track),
        ),
      if (liked.length >= 5)
        HeroEntry(
          kick: 'Your likes',
          title: 'Liked songs',
          why: 'Shuffle ${plural(liked.length, 'song')} you liked',
          art: (size) => CoverCollage(urls: [for (final t in liked.take(8)) t.artworkUrl], size: size, radius: 0),
          onOpen: () => context.openSmart('liked'),
          onPlay: () => s.player.playContext(const QueueContext(type: 'liked', id: 'liked', title: 'Liked songs'), liked, shuffle: true),
        ),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Space.s),
      child: HeroCarousel(entries: entries),
    );
  }
}

/// The artist you've played most among recent songs (by plays in the list),
/// with one of their songs to start a radio from; null with no history.
({ArtistRef artist, Track track})? topRecentArtist(List<Track> recent) {
  final count = <String, (int, ArtistRef, Track)>{};
  for (final t in recent) {
    final a = t.artists.firstOrNull;
    if (a == null || t.videoId == null) continue;
    final k = a.id ?? a.name.toLowerCase();
    final prev = count[k];
    count[k] = ((prev?.$1 ?? 0) + 1, a, prev?.$3 ?? t);
  }
  if (count.isEmpty) return null;
  final best = count.values.reduce((x, y) => y.$1 > x.$1 ? y : x);
  return best.$1 < 2 ? null : (artist: best.$2, track: best.$3);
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

/// Counts a tap inside a Home section as using it, for the learned order,
/// and notes when the section first showed up. Stored on this device only.
class _Tracked extends ConsumerStatefulWidget {
  const _Tracked({required this.id, required this.child});
  final String id;
  final Widget child;

  @override
  ConsumerState<_Tracked> createState() => _TrackedState();
}

class _TrackedState extends ConsumerState<_Tracked> {
  Offset? _down;
  DateTime? _at;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final u = ref.read(homeUsageProvider).value;
      if (u != null && !u.firstSeen.containsKey(widget.id)) {
        unawaited(_HomeUsageStore.update(ref, (x) => x.seen([widget.id], DateTime.now().millisecondsSinceEpoch)));
      }
    });
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (e) {
      _down = e.position;
      _at = DateTime.now();
    },
    onPointerUp: (e) {
      final d = _down;
      final at = _at;
      _down = null;
      if (d == null || at == null) return;
      // A tap, not a scroll or a long press.
      if ((e.position - d).distance < 12 && DateTime.now().difference(at) < const Duration(milliseconds: 500)) {
        unawaited(_HomeUsageStore.update(ref, (x) => x.recorded(widget.id, DateTime.now().millisecondsSinceEpoch)));
      }
    },
    child: widget.child,
  );
}

/// Keeps the latest usage in memory and writes it through. The order on
/// screen only changes the next time Home is built, so nothing jumps while
/// you're looking at it.
abstract final class _HomeUsageStore {
  static HomeUsage? _latest;

  static Future<void> update(WidgetRef ref, HomeUsage Function(HomeUsage) change) async {
    final s = ref.read(servicesProvider);
    _latest = change(_latest ?? ref.read(homeUsageProvider).value ?? const HomeUsage());
    await s.db.kvSet('home_usage_v1', jsonEncode(_latest!.toJson()));
  }
}

/// Sections you haven't used in a while, behind one button at the end.
class _MoreSections extends StatefulWidget {
  const _MoreSections({required this.children});
  final List<Widget> children;

  @override
  State<_MoreSections> createState() => _MoreSectionsState();
}

class _MoreSectionsState extends State<_MoreSections> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if (_open) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: widget.children);
    final n = widget.children.length;
    return Padding(
      padding: const EdgeInsets.only(top: Space.xl),
      child: Center(
        child: YButton(
          label: 'Show $n more ${n == 1 ? 'section' : 'sections'}',
          kind: YButtonKind.tertiary,
          compact: true,
          onPressed: () => setState(() => _open = true),
        ),
      ),
    );
  }
}
