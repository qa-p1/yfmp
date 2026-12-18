import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/glass.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/rise_in.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/menus.dart';
import '../common/sheets.dart';
import '../common/toast.dart';
import '../common/track_row.dart';

/// Collection pages (album, playlists, mixes, artist): a tinted header that
/// scrolls away, a bar that fades in with the title once it has.
class DetailScaffold extends StatefulWidget {
  const DetailScaffold({required this.title, required this.header, required this.slivers, this.actions = const [], this.onRefresh, super.key});
  final String title;
  final Widget header;
  final List<Widget> slivers;
  final List<Widget> actions;
  final Future<void> Function()? onRefresh;

  @override
  State<DetailScaffold> createState() => _DetailScaffoldState();
}

class _DetailScaffoldState extends State<DetailScaffold> {
  final _scroll = ScrollController();
  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final o = ((_scroll.offset - 240) / 70).clamp(0.0, 1.0);
      if (o != _opacity) setState(() => _opacity = o);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomPad = MediaQuery.sizeOf(context).width < Layout.compactMax ? Layout.scrollEnd : Space.x3;
    Widget list = RiseScope(
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(child: widget.header),
          ...widget.slivers,
          SliverToBoxAdapter(child: SizedBox(height: bottomPad)),
        ],
      ),
    );
    if (widget.onRefresh case final refresh?) {
      list = RefreshIndicator.adaptive(
        onRefresh: () async {
          unawaited(HapticFeedback.lightImpact());
          await refresh();
        },
        color: c.text1,
        backgroundColor: c.surface2,
        edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
        child: list,
      );
    }
    final canPop = GoRouter.of(context).canPop();
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          Positioned.fill(child: list),
          BackToTop(controller: _scroll),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: DetailBar(
              progress: _opacity,
              title: widget.title,
              leading: canPop ? YIconButton(icon: YIcons.back, label: 'Back', size: 22, onPressed: () => context.pop()) : null,
              actions: widget.actions,
            ),
          ),
        ],
      ),
    );
  }
}

/// The bar over a collection page. At the top it's clear and its buttons
/// sit in small frosted circles so they read over any cover; as the header
/// scrolls away it frosts over, the title rises into place and a hairline
/// marks the edge.
class DetailBar extends StatelessWidget {
  const DetailBar({required this.progress, required this.title, this.leading, this.actions = const [], super.key});

  /// 0 at the top of the page, 1 once the header has scrolled away.
  final double progress;
  final String title;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = progress.clamp(0.0, 1.0);
    final blur = glassBlurSupported && !MediaQuery.highContrastOf(context);
    Widget bar = DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg.withValues(alpha: t * (blur ? 0.72 : 0.97)),
        border: Border(
          bottom: BorderSide(color: c.line.withValues(alpha: t)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              const SizedBox(width: Space.xs),
              if (leading is YIconButton) BarFrost(solid: t, child: leading!) else if (leading != null) leading!,
              const SizedBox(width: Space.xs),
              Expanded(
                child: Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - t)),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.headline.copyWith(color: c.text1, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              for (final a in actions)
                if (a is YIconButton) BarFrost(solid: t, child: a) else a,
              const SizedBox(width: Space.xs),
            ],
          ),
        ),
      ),
    );
    if (blur && t > 0.01) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24 * t, sigmaY: 24 * t),
          child: bar,
        ),
      );
    }
    return bar;
  }
}

/// Puts an icon button in a frosted circle while the bar is clear, so it
/// stays readable over a bright cover, and fades the circle as the bar fills.
class BarFrost extends StatelessWidget {
  const BarFrost({required this.child, this.solid = 0, super.key});
  final Widget child;

  /// How far the bar behind has filled in, 0 to 1.
  final double solid;

  @override
  Widget build(BuildContext context) {
    final a = 1 - solid.clamp(0.0, 1.0);
    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.bg.withValues(alpha: 0.42 * a),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Play / Shuffle plus extra buttons under a collection header.
List<Widget> playActions(WidgetRef ref, QueueContext ctx, List<Track> tracks, {List<Widget> extra = const []}) {
  final s = ref.read(servicesProvider);
  final enabled = tracks.isNotEmpty;
  return [
    YButton(label: 'Play', icon: YIcons.play, onPressed: enabled ? () => s.player.playContext(ctx, tracks) : null),
    YButton(label: 'Shuffle', icon: YIcons.shuffle, kind: YButtonKind.secondary, onPressed: enabled ? () => s.player.playContext(ctx, tracks, shuffle: true) : null),
    ...extra,
  ];
}

/// Downloads every track, or shows progress / removes when all are saved.
class DownloadAllButton extends ConsumerWidget {
  const DownloadAllButton({required this.tracks, super.key});
  final List<Track> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final map = ref.watch(downloadMapProvider).value ?? const {};
    final online = tracks.where((t) => !t.isLocal).toList();
    if (online.isEmpty) return const SizedBox.shrink();
    final done = online.where((t) => map[t.id]?.state == 'done').length;
    final active = online.where((t) => const {'queued', 'running'}.contains(map[t.id]?.state)).length;
    final all = done == online.length;
    return YIconButton(
      icon: all ? YIcons.downloaded : YIcons.download,
      label: all
          ? 'Downloaded'
          : active > 0
          ? 'Downloading $done of ${online.length}'
          : 'Download',
      color: all || active > 0 ? c.accentText : c.text1,
      onPressed: () async {
        final s = ref.read(servicesProvider);
        if (all) {
          final ok = await confirm(context, title: 'Remove downloads?', message: '${plural(online.length, 'song')} will need internet to play.', action: 'Remove');
          if (ok) {
            for (final t in online) {
              await s.downloads.remove(t.id);
            }
          }
        } else {
          await s.downloads.enqueue(online);
          showToast('Downloading ${plural(online.length - done, 'song')}');
        }
      },
    );
  }
}

enum TrackSort {
  custom('Default order'),
  title('Title'),
  artist('Artist'),
  album('Album'),
  length('Length'),
  added('Recently added');

  const TrackSort(this.label);
  final String label;
}

/// Filters and sorts [tracks] for a list view; returns indices into
/// [tracks] so actions still act on the real items (pure, unit-tested).
List<int> trackView(List<Track> tracks, {String query = '', TrackSort sort = TrackSort.custom, List<int>? addedAt}) {
  final q = query.trim().toLowerCase();
  final idx = [
    for (var i = 0; i < tracks.length; i++)
      if (q.isEmpty || '${tracks[i].title} ${tracks[i].artistLine} ${tracks[i].albumTitle ?? ''}'.toLowerCase().contains(q)) i,
  ];
  int byText(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());
  switch (sort) {
    case TrackSort.custom:
      break;
    case TrackSort.title:
      idx.sort((a, b) => byText(tracks[a].title, tracks[b].title));
    case TrackSort.artist:
      idx.sort((a, b) => byText(tracks[a].artistLine, tracks[b].artistLine));
    case TrackSort.album:
      idx.sort((a, b) => byText(tracks[a].albumTitle ?? '', tracks[b].albumTitle ?? ''));
    case TrackSort.length:
      idx.sort((a, b) => (tracks[a].durationMs ?? 0).compareTo(tracks[b].durationMs ?? 0));
    case TrackSort.added:
      if (addedAt != null) idx.sort((a, b) => addedAt[b].compareTo(addedAt[a]));
  }
  return idx;
}

/// A list of tracks for a collection, numbered for albums. Above it: find in
/// list, sort, and Select for working with several songs at once (ANM
/// parity). Ctrl/⌘-click toggles a song, Shift-click selects a range.
class TrackListSliver extends ConsumerStatefulWidget {
  const TrackListSliver({
    required this.tracks,
    required this.context,
    this.numbered = false,
    this.showArt = true,
    this.onRemove,
    this.onRemoveMany,
    this.addedAt,
    this.tools = true,
    this.sortable = true,
    this.groupDiscs = false,
    super.key,
  });
  final List<Track> tracks;
  final QueueContext context;
  final bool numbered;
  final bool showArt;
  final void Function(int index)? onRemove;
  final void Function(List<int> indices)? onRemoveMany;

  /// Per-track add time, enabling "Recently added".
  final List<int>? addedAt;
  final bool tools;
  final bool sortable;

  /// Album pages: "Disc 2" headers when songs span several discs.
  final bool groupDiscs;

  @override
  ConsumerState<TrackListSliver> createState() => _TrackListSliverState();
}

class _TrackListSliverState extends ConsumerState<TrackListSliver> {
  final _query = TextEditingController();
  bool _searching = false;
  TrackSort _sort = TrackSort.custom;
  bool _selecting = false;
  final _selected = <int>{};
  int? _anchor;

  @override
  void didUpdateWidget(TrackListSliver old) {
    super.didUpdateWidget(old);
    if (old.tracks.length != widget.tracks.length) {
      _selected.removeWhere((i) => i >= widget.tracks.length);
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _endSelect() => setState(() {
    _selecting = false;
    _selected.clear();
    _anchor = null;
  });

  void _closeSearch() => setState(() {
    _query.clear();
    _searching = false;
  });

  void _tap(List<int> view, int pos) {
    final i = view[pos];
    final keys = HardwareKeyboard.instance;
    final toggle = keys.isControlPressed || keys.isMetaPressed;
    if (keys.isShiftPressed && _anchor != null && view.contains(_anchor)) {
      final a = view.indexOf(_anchor!);
      setState(() {
        _selecting = true;
        for (var k = a < pos ? a : pos; k <= (a < pos ? pos : a); k++) {
          _selected.add(view[k]);
        }
      });
      return;
    }
    if (toggle || _selecting) {
      setState(() {
        _selecting = true;
        _anchor = i;
        if (!_selected.remove(i)) _selected.add(i);
        if (_selected.isEmpty) _selecting = false;
      });
      return;
    }
    _anchor = i;
    ref.read(servicesProvider).player.playContext(widget.context, [for (final k in view) widget.tracks[k]], startIndex: pos);
  }

  Widget _toolbar(BuildContext context, List<int> view) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    if (_selecting) {
      final chosen = [
        for (final i in view)
          if (_selected.contains(i)) widget.tracks[i],
      ];
      final canRemove = widget.onRemove != null || widget.onRemoveMany != null;
      return Row(
        children: [
          YIconButton(icon: YIcons.close, label: 'Clear selection', onPressed: _endSelect),
          Text('${_selected.length} selected', style: TypeScale.bodyStrong.copyWith(color: c.text1)),
          const Spacer(),
          YIconButton(
            icon: YIcons.selectAll,
            label: _selected.length == view.length ? 'Select none' : 'Select all',
            onPressed: () => setState(() => _selected.length == view.length ? _selected.clear() : _selected.addAll(view)),
          ),
          YIconButton(icon: YIcons.play, label: 'Play selected', onPressed: chosen.isEmpty ? null : () => s.player.playContext(widget.context, chosen)),
          YIconButton(
            icon: YIcons.queue,
            label: 'Add selected to queue',
            onPressed: chosen.isEmpty
                ? null
                : () {
                    s.player.addToQueue(chosen);
                    showToast('Added ${plural(chosen.length, 'song')} to the queue');
                  },
          ),
          YIconButton(icon: YIcons.addToPlaylist, label: 'Add selected to a playlist', onPressed: chosen.isEmpty ? null : () => showAddToPlaylist(context, ref, chosen)),
          YIconButton(
            icon: YIcons.download,
            label: 'Download selected',
            onPressed: chosen.where((t) => !t.isLocal).isEmpty
                ? null
                : () async {
                    final online = chosen.where((t) => !t.isLocal).toList();
                    await s.downloads.enqueue(online);
                    showToast('Downloading ${plural(online.length, 'song')}');
                  },
          ),
          if (canRemove)
            YIconButton(
              icon: YIcons.delete,
              label: 'Remove selected',
              color: c.danger,
              onPressed: chosen.isEmpty
                  ? null
                  : () {
                      final idx = _selected.toList()..sort((a, b) => b.compareTo(a));
                      if (widget.onRemoveMany != null) {
                        widget.onRemoveMany!(idx);
                      } else {
                        idx.forEach(widget.onRemove!);
                      }
                      _endSelect();
                    },
            ),
        ],
      );
    }
    return Row(
      children: [
        if (_searching)
          Expanded(
            child: CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.escape): _closeSearch},
              child: TextField(
                controller: _query,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                style: TypeScale.callout.copyWith(color: c.text1),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Find in this list',
                  prefixIcon: Icon(YIcons.search, size: 18, color: c.text2),
                  suffixIcon: YIconButton(icon: YIcons.close, label: 'Close find', size: 16, onPressed: _closeSearch),
                  filled: true,
                  fillColor: c.surface2,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.control), borderSide: BorderSide.none),
                ),
              ),
            ),
          )
        else ...[
          YIconButton(icon: YIcons.search, label: 'Find in this list', onPressed: () => setState(() => _searching = true)),
          if (_sort != TrackSort.custom)
            Padding(
              padding: const EdgeInsets.only(left: Space.xs),
              child: Text('Sorted by ${_sort.label.toLowerCase()}', style: TypeScale.subhead.copyWith(color: c.text2)),
            ),
          const Spacer(),
        ],
        if (widget.sortable)
          YIconButton(
            icon: YIcons.sort,
            label: 'Sort',
            color: _sort == TrackSort.custom ? null : c.accentText,
            onPressed: () async {
              final v = await pickOne(
                context,
                title: 'Sort by',
                value: _sort,
                options: {
                  for (final o in TrackSort.values)
                    if ((o != TrackSort.added || widget.addedAt != null) && (o != TrackSort.album || !widget.numbered)) o: o.label,
                },
              );
              if (v != null && mounted) setState(() => _sort = v);
            },
          ),
        YIconButton(icon: YIcons.select, label: 'Select songs', onPressed: () => setState(() => _selecting = true)),
      ],
    );
  }

  @override
  Widget build(BuildContext ctx) {
    final w = MediaQuery.sizeOf(ctx).width;
    final g = Layout.gutter(w);
    final c = ctx.colors;
    final tracks = widget.tracks;
    final view = trackView(tracks, query: _query.text, sort: _sort, addedAt: widget.addedAt);
    final discs = widget.groupDiscs && _sort == TrackSort.custom && _query.text.isEmpty ? {for (final t in tracks) t.discNo ?? 1} : const <int>{};
    final showDiscs = discs.length > 1;
    final showTools = widget.tools && tracks.length > 1;

    Widget row(int pos) {
      final i = view[pos];
      final sel = _selected.contains(i);
      final tile = TrackRow(
        track: tracks[i],
        index: widget.numbered ? (tracks[i].trackNo ?? i + 1) : null,
        showArt: widget.showArt,
        onTap: () => _tap(view, pos),
        onRemoveFromPlaylist: widget.onRemove == null ? null : () => widget.onRemove!(i),
      );
      final body = !_selecting
          ? tile
          : Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: Space.xs, right: Space.xs),
                  child: SelectDot(selected: sel),
                ),
                Expanded(child: tile),
              ],
            );
      final header = showDiscs && (pos == 0 || (tracks[view[pos - 1]].discNo ?? 1) != (tracks[i].discNo ?? 1))
          ? Padding(
              padding: const EdgeInsets.fromLTRB(Space.s, Space.l, 0, Space.xs),
              child: Text(
                'Disc ${tracks[i].discNo ?? 1}',
                style: TypeScale.footnote.copyWith(color: c.text2, fontWeight: FontWeight.w700),
              ),
            )
          : null;
      final decorated = !_selecting
          ? body
          : AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(color: sel ? c.accent.withValues(alpha: 0.10) : Colors.transparent, borderRadius: BorderRadius.circular(Radii.control)),
              child: body,
            );
      return RiseIn(
        index: pos,
        child: header == null ? decorated : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [header, decorated]),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        if (showTools)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(g - Space.s, Space.xs, g - Space.s, Space.xs),
              child: SizedBox(height: 44, child: _toolbar(ctx, view)),
            ),
          ),
        if (view.isEmpty && _query.text.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: g, vertical: Space.xl),
              child: Text('No songs match “${_query.text.trim()}”.', style: TypeScale.body.copyWith(color: c.text2)),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: g - Space.s),
          sliver: SliverList.builder(itemCount: view.length, itemBuilder: (_, pos) => row(pos)),
        ),
      ],
    );
  }
}

/// Loading / error wrapper for detail pages.
class DetailLoading extends StatelessWidget {
  const DetailLoading({this.error, this.onRetry, super.key});
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        leading: GoRouter.of(context).canPop() ? YIconButton(icon: YIcons.back, label: 'Back', onPressed: () => context.pop()) : null,
      ),
      body: error != null
          ? ErrorState(message: userMessage(error!), onRetry: onRetry)
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: g),
              child: const Column(
                children: [
                  SizedBox(height: Space.l),
                  Skeleton(width: 220, height: 220, radius: Radii.artLarge),
                  SizedBox(height: Space.xl),
                  Skeleton(width: 200, height: 24),
                  SizedBox(height: Space.s),
                  Skeleton(width: 140),
                  SizedBox(height: Space.xxl),
                  Expanded(child: SkeletonRows()),
                ],
              ),
            ),
    );
  }
}

String collectionStats(List<Track> tracks, {int? year, String? kind}) {
  final ms = tracks.fold<int>(0, (a, t) => a + (t.durationMs ?? 0));
  return [?kind, if (year != null) '$year', plural(tracks.length, 'song'), if (ms > 0) formatLength(Duration(milliseconds: ms))].join(' · ');
}

/// Calls [f], swallowing errors into a toast.
void guarded(Future<void> Function() f) => unawaited(f().catchError((Object e) => showToast(userMessage(e))));
