import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/fade.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/utils/links.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/rise_in.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../../engine/youtube/youtube_music.dart';
import '../common/art_glow.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/open_link.dart';
import '../common/tiles.dart';
import '../common/track_row.dart';
import '../home/home_page.dart';
import '../shell/shortcuts.dart' show appShortcutsFocus;
import 'chart_screen.dart';
import 'search_recent.dart';

const List<(String, SearchFilter)> _filters = [
  ('All', SearchFilter.all),
  ('Songs', SearchFilter.songs),
  ('Albums', SearchFilter.albums),
  ('Artists', SearchFilter.artists),
  ('Playlists', SearchFilter.playlists),
  ('Videos', SearchFilter.videos),
];

/// Search (spec 03 §6): idle shows recent searches, your artists, charts and
/// moods as cover cards; typing shows
/// suggestions and library matches; submitting shows results by type.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

/// Bumped when something asks for the search field (the Search tab, / or
/// Ctrl F), so typing goes straight into it.
final searchFocusRequests = ValueNotifier<int>(0);

class _SearchPageState extends ConsumerState<SearchPage> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String _typed = '';
  String? _submitted;
  int _filter = 0;

  void _focusField() {
    if (!mounted) return;
    _focus.requestFocus();
    _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);
  }

  @override
  void initState() {
    super.initState();
    searchFocusRequests.addListener(_focusField);
    _text.addListener(() {
      if (_text.text != _typed) {
        setState(() {
          _typed = _text.text;
          if (_typed.trim() != _submitted) _submitted = null;
        });
      }
    });
  }

  @override
  void dispose() {
    searchFocusRequests.removeListener(_focusField);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(String q) {
    final query = q.trim();
    if (query.isEmpty) return;
    final link = parseLink(query);
    if (link != null) {
      unawaited(openLink(context, ref, link));
      return;
    }
    _text.text = query;
    _focus.unfocus();
    setState(() {
      _typed = query;
      _submitted = query;
    });
    unawaited(ref.read(servicesProvider).library.addSearch('query', query, query));
  }

  void _remember(MediaItem item) {
    final kind = switch (item) {
      TrackItem() => 'track',
      AlbumItem() => 'album',
      ArtistItem() => 'artist',
      PlaylistItem() => 'playlist',
    };
    unawaited(ref.read(servicesProvider).library.addSearch(kind, item.id, item.title));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final body = switch ((_typed.trim().isEmpty, _submitted)) {
      (true, _) => _Idle(onQuery: _submit),
      (false, null) => _Typing(query: _typed.trim(), onQuery: _submit, onRemember: _remember),
      (false, final q?) => _Results(query: q, filter: _filters[_filter].$2, onRemember: _remember),
    };
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          const Positioned(left: 0, right: 0, top: 0, child: ArtGlow(height: 420)),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(g, Space.l, g, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Search', style: TypeScale.largeTitle.copyWith(color: c.text1)),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(g, Space.m, g, Space.s),
                  child: Shortcuts(
                    shortcuts: const {SingleActivator(LogicalKeyboardKey.escape): DismissIntent()},
                    child: Actions(
                      actions: {DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => _text.clear())},
                      child: TextField(
                        controller: _text,
                        focusNode: _focus,
                        // Clicking elsewhere hands keys back to the app shortcuts.
                        onTapOutside: (_) => appShortcutsFocus.requestFocus(),
                        textInputAction: TextInputAction.search,
                        onSubmitted: _submit,
                        style: TypeScale.body.copyWith(color: c.text1),
                        decoration: InputDecoration(
                          hintText: 'Songs, albums, artists, or a link',
                          prefixIcon: Icon(YIcons.search, color: c.text2),
                          suffixIcon: _typed.isEmpty ? null : YIconButton(icon: YIcons.close, label: 'Clear', size: 18, color: c.text2, onPressed: _text.clear),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_submitted != null)
                  ChipBar(
                    labels: [for (final f in _filters) f.$1],
                    selected: _filter,
                    onSelect: (i) => setState(() => _filter = i ?? 0),
                    padding: EdgeInsets.symmetric(horizontal: g),
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Idle extends ConsumerWidget {
  const _Idle({required this.onQuery});
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final all = ref.watch(searchHistoryProvider).value ?? const [];
    final history = dedupeRecentSearches(all, label: (h) => h.label, isQuery: (h) => h.kind == 'query');
    final moods = ref.watch(moodsProvider).value ?? const <MoodCategory>[];
    final feed = ref.watch(homeProvider).value;
    final artists = yourArtists(ref.watch(followedArtistsProvider).value ?? const [], ref.watch(recentTracksProvider).value ?? const []);
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final cols = w >= Layout.expandedMin ? 4 : (w >= Layout.compactMax ? 3 : 2);
    final charts = [
      if (feed != null && feed.global.isNotEmpty) ('global', feed.global),
      if (feed != null && feed.regional.isNotEmpty) ('region', feed.regional),
    ];
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (history.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Gutter(
              child: SectionHeader(
                title: 'Recent',
                top: Space.l,
                trailing: YButton(
                  label: 'Clear',
                  kind: YButtonKind.tertiary,
                  compact: true,
                  onPressed: () async {
                    await s.settings.set(Settings.pinnedSearches, '');
                    await s.library.clearSearches();
                  },
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: history.length,
            itemBuilder: (_, i) {
              final h = history[i];
              return Dismissible(
                key: ValueKey(h.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: c.danger.withValues(alpha: 0.16),
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: g),
                  child: Icon(YIcons.delete, color: c.danger),
                ),
                onDismissed: (_) => s.library.removeSearch(h),
                child: _RecentRow(
                  kind: h.kind,
                  label: h.label,
                  onTap: () async {
                    switch (h.kind) {
                      case 'album':
                        context.openAlbum(h.value);
                      case 'artist':
                        context.openArtist(h.value);
                      case 'playlist':
                        context.openRemotePlaylist(h.value);
                      case 'track':
                        final t = await s.library.trackById(h.value);
                        if (t != null) await s.player.startRadio(t);
                      default:
                        onQuery(h.value);
                    }
                  },
                ),
              );
            },
          ),
        ],
        if (artists.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Your artists')),
          ),
          SliverToBoxAdapter(
            child: MediaShelf(items: [for (final a in artists) ArtistItem(a)], onOpen: context.openItem),
          ),
        ],
        if (charts.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Charts')),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: g),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: Space.m, crossAxisSpacing: Space.m),
              itemCount: charts.length,
              itemBuilder: (_, i) => _CoverCard(
                title: chartTitle(charts[i].$1, s.region),
                urls: [for (final t in charts[i].$2.take(4)) t.artworkUrl],
                onTap: () => context.openChart(charts[i].$1),
              ),
            ),
          ),
        ],
        if (moods.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Moods and genres')),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: g),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: Space.m, crossAxisSpacing: Space.m),
              itemCount: moods.length,
              itemBuilder: (_, i) => _MoodCard(mood: moods[i]),
            ),
          ),
        ],
        if (history.isEmpty && moods.isEmpty && artists.isEmpty && charts.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(icon: YIcons.search, title: 'Search', message: 'Find songs, albums and artists. You can also paste a YouTube link.'),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
  }
}

/// Artists you follow first, then the ones you've played lately, once each.
List<ArtistSummary> yourArtists(List<ArtistSummary> followed, List<Track> recent, {int limit = 16}) {
  final seen = <String>{};
  return [
    for (final a in followed)
      if (seen.add(a.id)) a,
    for (final t in recent)
      for (final a in t.artists.take(1))
        if (a.id != null && seen.add(a.id!)) ArtistSummary(id: a.id!, name: a.name),
  ].take(limit).toList();
}

/// One recent search: a quiet icon by kind and the name. Swipe to remove.
class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.kind, required this.label, required this.onTap});
  final String kind;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (icon, what) = switch (kind) {
      'album' => (YIcons.library, 'Album'),
      'artist' => (YIcons.artist, 'Artist'),
      'playlist' => (YIcons.addToPlaylist, 'Playlist'),
      'track' => (YIcons.note, 'Song'),
      _ => (YIcons.history, null),
    };
    return Semantics(
      button: true,
      label: what == null ? 'Search again for $label' : '$what, $label',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Gutter(
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                Icon(icon, size: 20, color: c.text2),
                const SizedBox(width: Space.l),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.body.copyWith(color: c.text1),
                  ),
                ),
                if (what != null) Text(what, style: TypeScale.footnote.copyWith(color: c.text2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A square card of four covers under a dark fade, with its name.
class _CoverCard extends StatelessWidget {
  const _CoverCard({required this.title, required this.urls, required this.onTap});
  final String title;
  final List<String?> urls;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                fit: StackFit.expand,
                children: [
                  if (urls.every((u) => u == null)) ColoredBox(color: c.surface2) else CoverCollage(urls: urls, size: box.maxWidth, radius: 0),
                  const Positioned(left: 0, right: 0, bottom: 0, height: 110, child: SoftFade(color: Color(0xFF000000), maxAlpha: 0.78)),
                  Positioned(
                    left: Space.m,
                    right: Space.m,
                    bottom: Space.m,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.headline.copyWith(color: const Color(0xFFFFFFFF), fontWeight: FontWeight.w800, height: 1.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A mood or genre shown through the covers of the playlists inside it.
class _MoodCard extends ConsumerWidget {
  const _MoodCard({required this.mood});
  final MoodCategory mood;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelves = ref.watch(moodPageProvider(mood)).value ?? const <Shelf>[];
    final urls = <String?>[
      for (final sh in shelves)
        for (final i in sh.items)
          if (i.artworkUrl != null) i.artworkUrl,
    ].take(4).toList();
    return _CoverCard(title: mood.title, urls: urls, onTap: () => context.openMood(mood));
  }
}

class _Typing extends ConsumerWidget {
  const _Typing({required this.query, required this.onQuery, required this.onRemember});
  final String query;
  final ValueChanged<String> onQuery;
  final ValueChanged<MediaItem> onRemember;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final link = parseLink(query);
    final suggestions = link != null ? const <String>[] : ref.watch(suggestionsProvider(query)).value ?? const <String>[];
    final mine = link != null ? const <Track>[] : ref.watch(librarySearchProvider(query)).value ?? const <Track>[];
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(horizontal: g - Space.s),
      children: [
        if (link != null)
          _SuggestionRow(
            icon: YIcons.playCircle,
            strong: true,
            text: switch (link) {
              SongLink() => 'Play this song',
              AlbumLink() => 'Open album',
              ArtistLink() => 'Open artist',
              PlaylistLink() => 'Open playlist',
              PairLink() => 'Pair this device',
            },
            detail: query,
            onTap: () => openLink(context, ref, link),
          ),
        for (final q in suggestions.take(8)) _SuggestionRow(text: q, onTap: () => onQuery(q)),
        if (mine.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.s, Space.l, Space.s, Space.xs),
            child: Text('In your library', style: TypeScale.footnote.copyWith(color: c.text2)),
          ),
          for (final t in mine.take(4))
            TrackRow(
              track: t,
              onTap: () {
                onRemember(TrackItem(t));
                unawaited(
                  s.player.playTrack(
                    t,
                    context: QueueContext(type: 'search', id: query, title: query),
                    around: mine,
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}

/// Paginated results. "All" shows a top result and sections; a filter shows
/// one long list that loads more as you scroll.
class _Results extends ConsumerStatefulWidget {
  const _Results({required this.query, required this.filter, required this.onRemember});
  final String query;
  final SearchFilter filter;
  final ValueChanged<MediaItem> onRemember;

  @override
  ConsumerState<_Results> createState() => _ResultsState();
}

class _ResultsState extends ConsumerState<_Results> {
  final List<MediaItem> _more = [];
  String? _cont;
  bool _loadingMore = false;
  bool _seeded = false;
  SearchArgs? _args;

  SearchArgs get _key => (query: widget.query, filter: widget.filter);

  Future<void> _loadMore() async {
    if (_loadingMore || _cont == null) return;
    setState(() => _loadingMore = true);
    try {
      final r = await ref.read(servicesProvider).yt.search(widget.query, filter: widget.filter, continuation: _cont);
      setState(() {
        _more.addAll(_items(r));
        _cont = r.continuation;
      });
    } on Object {
      _cont = null;
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  static List<MediaItem> _items(SearchResults r) => [
    for (final t in r.songs) TrackItem(t),
    for (final a in r.albums) AlbumItem(a),
    for (final a in r.artists) ArtistItem(a),
    for (final p in r.playlists) PlaylistItem(p),
  ];

  void _open(MediaItem item, List<Track> songs) {
    widget.onRemember(item);
    final s = ref.read(servicesProvider);
    if (item is TrackItem) {
      final ctx = QueueContext(type: 'search', id: widget.query, title: widget.query);
      if (widget.filter == SearchFilter.all) {
        unawaited(s.player.startRadio(item.track));
      } else {
        unawaited(s.player.playTrack(item.track, context: ctx, around: songs));
      }
    } else {
      context.openItem(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_args != _key) {
      _args = _key;
      _more.clear();
      _cont = null;
      _seeded = false;
    }
    final async = ref.watch(searchProvider(_key));
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return switch (async) {
      AsyncError(:final error) => ErrorState(message: userMessage(error), onRetry: () => ref.invalidate(searchProvider(_key))),
      AsyncData(:final value) when value.isEmpty => EmptyState(icon: YIcons.search, title: 'No results', message: 'Nothing for “${widget.query}”. Check the spelling or try fewer words.'),
      AsyncData(:final value) => widget.filter == SearchFilter.all ? _all(value, g) : _list(value, g),
      _ => Padding(
        padding: EdgeInsets.symmetric(horizontal: g),
        child: const SkeletonRows(),
      ),
    };
  }

  Widget _all(SearchResults r, double g) {
    final c = context.colors;
    final top = r.top;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (top != null)
          SliverToBoxAdapter(
            child: Gutter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Top result', top: Space.l),
                  _TopResult(item: top, onOpen: () => _open(top, r.songs)),
                ],
              ),
            ),
          ),
        if (r.songs.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Songs')),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: g - Space.s),
            sliver: SliverList.builder(
              itemCount: r.songs.length.clamp(0, 6),
              itemBuilder: (_, i) => TrackRow(track: r.songs[i], onTap: () => _open(TrackItem(r.songs[i]), r.songs)),
            ),
          ),
        ],
        for (final (title, items) in [
          ('Albums', [for (final a in r.albums) AlbumItem(a)]),
          ('Artists', [for (final a in r.artists) ArtistItem(a)]),
          ('Playlists', [for (final p in r.playlists) PlaylistItem(p)]),
        ])
          if (items.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Gutter(child: SectionHeader(title: title)),
            ),
            SliverToBoxAdapter(
              child: MediaShelf(items: items, onOpen: (i) => _open(i, r.songs)),
            ),
          ],
        SliverToBoxAdapter(
          child: SizedBox(
            height: Layout.scrollEnd,
            child: ColoredBox(color: c.bg),
          ),
        ),
      ],
    );
  }

  Widget _list(SearchResults r, double g) {
    if (!_seeded) {
      _seeded = true;
      _cont = r.continuation;
    }
    final items = [..._items(r), ..._more];
    final songs = [
      for (final i in items)
        if (i is TrackItem) i.track,
    ];
    return RiseScope(
      key: ObjectKey(r),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 600) unawaited(_loadMore());
          return false;
        },
        child: ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(g - Space.s, Space.s, g - Space.s, Layout.scrollEnd),
          itemCount: items.length + (_loadingMore ? 1 : 0),
          itemBuilder: (_, i) {
            if (i >= items.length) {
              return const Padding(
                padding: EdgeInsets.all(Space.l),
                child: Center(
                  child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, strokeCap: StrokeCap.round)),
                ),
              );
            }
            return RiseIn(
              index: i,
              child: switch (items[i]) {
                TrackItem(:final track) => TrackRow(track: track, onTap: () => _open(items[i], songs)),
                final other => _ItemRow(item: other, onTap: () => _open(other, songs)),
              },
            );
          },
        ),
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item, required this.onTap});
  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final (art, sub, circle) = switch (item) {
      AlbumItem(:final album) => (album.artworkUrl, [album.kind.label, album.artistLine, if (album.year != null) '${album.year}'].join(' · '), false),
      ArtistItem(:final artist) => (artist.thumbnailUrl, artist.subtitle ?? 'Artist', true),
      PlaylistItem(:final playlist) => (playlist.artworkUrl, playlist.subtitle ?? 'Playlist', false),
      TrackItem(:final track) => (track.artworkUrl, track.artistLine, false),
    };
    return Pressable(
      scale: PressScale.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        onLongPress: () {
          unawaited(HapticFeedback.lightImpact());
          showItemMenu(context, ref, item);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s - 2),
          child: Row(
            children: [
              ArtworkImage(url: art, size: Layout.rowArt, circle: circle),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.copyWith(color: c.text1, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.subhead.copyWith(color: c.text2),
                    ),
                  ],
                ),
              ),
              YIconButton(icon: YIcons.more, label: 'More', size: 20, color: c.text2, onPressed: () => showItemMenu(context, ref, item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopResult extends ConsumerWidget {
  const _TopResult({required this.item, required this.onOpen});
  final MediaItem item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final (art, sub, circle) = switch (item) {
      AlbumItem(:final album) => (album.artworkUrl, '${album.kind.label} · ${album.artistLine}', false),
      ArtistItem(:final artist) => (artist.thumbnailUrl, artist.subtitle ?? 'Artist', true),
      PlaylistItem(:final playlist) => (playlist.artworkUrl, playlist.subtitle ?? 'Playlist', false),
      TrackItem(:final track) => (track.artworkUrl, 'Song · ${track.artistLine}', false),
    };
    return Material(
      color: c.text1.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        onLongPress: () => showItemMenu(context, ref, item),
        child: Padding(
          padding: const EdgeInsets.all(Space.l),
          child: Row(
            children: [
              ArtworkImage(url: art, size: 100, circle: circle, radius: Radii.artLarge),
              const SizedBox(width: Space.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.title2.copyWith(color: c.text1, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.subhead.copyWith(color: c.text2),
                    ),
                  ],
                ),
              ),
              PlayButton(playing: false, size: 52, onPressed: () => playItem(ref, item)),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of the type-ahead: a search suggestion or a pasted link.
class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.text, required this.onTap, this.icon = YIcons.search, this.detail, this.strong = false});
  final String text;
  final String? detail;
  final IconData icon;
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      scale: PressScale.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: Space.s),
            child: Row(
              children: [
                SizedBox(width: 24, child: Icon(icon, size: 20, color: strong ? c.accentText : c.text2)),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (strong ? TypeScale.bodyStrong : TypeScale.body).copyWith(color: c.text1),
                      ),
                      if (detail != null)
                        Text(
                          detail!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TypeScale.subhead.copyWith(color: c.text2),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
