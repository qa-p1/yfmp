import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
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

const List<(String, SearchFilter)> _filters = [
  ('All', SearchFilter.all),
  ('Songs', SearchFilter.songs),
  ('Albums', SearchFilter.albums),
  ('Artists', SearchFilter.artists),
  ('Playlists', SearchFilter.playlists),
  ('Videos', SearchFilter.videos),
];

/// Search (spec 03 §6): idle shows recent searches and moods; typing shows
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusField());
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
    ref.watch(settingsTickProvider);
    final pins = s.settings.get(Settings.pinnedSearches).split(',').where((e) => e.isNotEmpty).toList();
    final all = ref.watch(searchHistoryProvider).value ?? const [];
    // Pinned first (in pin order), then the most recent others.
    final history = [for (final id in pins) ?all.where((h) => h.id == id).firstOrNull, ...all.where((h) => !pins.contains(h.id)).take(12)];
    void togglePin(String id) {
      final next = pins.contains(id) ? (pins..remove(id)) : [id, ...pins];
      s.settings.set(Settings.pinnedSearches, next.take(20).join(','));
    }

    final moods = ref.watch(moodsProvider).value ?? const <MoodCategory>[];
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final cols = w >= Layout.expandedMin ? 4 : (w >= Layout.compactMax ? 3 : 2);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (history.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Gutter(
              child: SectionHeader(
                title: 'Recent searches',
                top: Space.l,
                trailing: YButton(
                  label: 'Clear',
                  kind: YButtonKind.tertiary,
                  compact: true,
                  onPressed: () => s.library.clearSearches(keep: pins.toSet()),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: g - Space.m),
              child: SettingsGroup(
                children: [
                  for (final h in history)
                    SettingsTile(
                      icon: switch (h.kind) {
                        'album' => YIcons.library,
                        'artist' => YIcons.artist,
                        'playlist' => YIcons.addToPlaylist,
                        'track' => YIcons.note,
                        _ => YIcons.history,
                      },
                      title: h.label,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          YIconButton(
                            icon: pins.contains(h.id) ? YIcons.pinned : YIcons.pin,
                            label: pins.contains(h.id) ? 'Unpin' : 'Pin',
                            size: 18,
                            color: pins.contains(h.id) ? c.accentText : c.text2,
                            onPressed: () => togglePin(h.id),
                          ),
                          YIconButton(
                            icon: YIcons.close,
                            label: 'Remove',
                            size: 18,
                            color: c.text2,
                            onPressed: () {
                              if (pins.contains(h.id)) togglePin(h.id);
                              s.library.removeSearch(h);
                            },
                          ),
                        ],
                      ),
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
                ],
              ),
            ),
          ),
        ],
        if (moods.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: Gutter(child: SectionHeader(title: 'Browse all')),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: g),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisExtent: 96, mainAxisSpacing: Space.s, crossAxisSpacing: Space.s),
              itemCount: moods.length,
              itemBuilder: (_, i) => MoodTile(mood: moods[i], width: double.infinity),
            ),
          ),
        ],
        if (history.isEmpty && moods.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(icon: YIcons.search, title: 'Search', message: 'Find songs, albums and artists. You can also paste a YouTube link.'),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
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
