import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tint.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/lyrics/lrc.dart';
import '../../engine/models.dart';
import '../common/toast.dart';
import 'controls.dart';

/// Synced/plain lyrics (spec 03 §9.3): big bold lines, the current one
/// filling with colour as it is sung and held near the top, the rest dimmed
/// by distance. Moving on to the next line springs the list with a small
/// stagger. Tap a line to jump there; manual scrolling pauses follow for
/// 4 s ("Back to now").
class LyricsView extends ConsumerStatefulWidget {
  const LyricsView({required this.tint, this.compactHeader = false, super.key});
  final Tint tint;
  final bool compactHeader;

  @override
  ConsumerState<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends ConsumerState<LyricsView> {
  final _scroll = ScrollController();
  final _keys = <int, GlobalKey>{};
  int _active = -1;
  DateTime? _userScrolledAt;
  Timer? _resume;
  bool _programmatic = false;

  /// The last glide: how far the list jumped and from which line, so each
  /// line can start where it was and catch up a beat after the one above.
  double _shift = 0;
  int _shiftGen = 0;
  int _shiftFrom = 0;

  @override
  void dispose() {
    _resume?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _follow(int i, {bool glide = true}) {
    if (_userScrolledAt != null || !_scroll.hasClients) return;
    final ctx = _keys[i]?.currentContext;
    final box = ctx?.findRenderObject();
    if (box == null) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final pos = _scroll.position;
    final target = viewport.getOffsetToReveal(box, 0.22).offset.clamp(pos.minScrollExtent, pos.maxScrollExtent);
    final before = pos.pixels;
    final d = target - before;
    if (d.abs() < 1) return;
    if (context.reduceMotion) {
      _scroll.jumpTo(target);
      return;
    }
    _programmatic = true;
    if (glide && d.abs() < pos.viewportDimension * 0.7) {
      // Jump the list, then let every line spring from where it was, each a
      // beat after the line above (the stagger is what makes it feel alive).
      _scroll.jumpTo(target);
      setState(() {
        _shift = d;
        _shiftGen++;
        _shiftFrom = i;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _programmatic = false);
      return;
    }
    unawaited(_scroll.animateTo(target, duration: const Duration(milliseconds: 750), curve: Curves.easeOutCubic).whenComplete(() => _programmatic = false));
  }

  bool _onScroll(ScrollNotification n) {
    if (n is UserScrollNotification && !_programmatic && n.direction != ScrollDirection.idle) {
      setState(() => _userScrolledAt = DateTime.now());
      _resume?.cancel();
      _resume = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _userScrolledAt = null);
        _follow(_active, glide: false);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tint;
    final track = ref.watch(currentTrackProvider);
    if (track == null) {
      return Center(
        child: Text('Nothing playing', style: TypeScale.body.copyWith(color: t.text2)),
      );
    }
    final lyrics = ref.watch(lyricsProvider(track));
    ref.watch(settingsTickProvider);
    final s = ref.read(servicesProvider);
    final size = s.settings.get(Settings.lyricsSize);
    final wide = MediaQuery.sizeOf(context).width >= Layout.expandedMin;
    final base = wide ? TypeScale.lyricDesktop : TypeScale.lyricPhone;
    final scale = switch (size) {
      's' => 0.8,
      'l' => 1.2,
      _ => 1.0,
    };
    final style = base.copyWith(fontSize: base.fontSize! * scale * 1.07, fontWeight: FontWeight.w800, letterSpacing: -0.6, height: 1.2);

    return lyrics.when(
      loading: () => const Padding(padding: EdgeInsets.all(Space.xl), child: SkeletonRows(count: 6)),
      error: (e, _) => _NoLyrics(track: track, tint: t, onRetry: () => ref.invalidate(lyricsProvider(track))),
      data: (l) {
        if (l == null) return _NoLyrics(track: track, tint: t, onRetry: () => ref.invalidate(lyricsProvider(track)));
        final actions = _LyricsActions(track: track, lyrics: l, tint: t);
        if (!l.synced) {
          return Column(
            children: [
              actions,
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(Space.xl, Space.s, Space.xl, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Not synced', style: TypeScale.footnote.copyWith(color: t.text2)),
                      const SizedBox(height: Space.m),
                      SelectableText(
                        l.plain ?? '',
                        style: style.copyWith(color: t.text1.withValues(alpha: 0.88), fontSize: style.fontSize! * 0.75, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        final pos = ref.watch(nowPositionProvider).value?.$1 ?? Duration.zero;
        final now = ref.watch(nowPlayingProvider);
        final posMs = pos.inMilliseconds;
        final idx = activeLineIndex(l.lines, posMs);
        if (idx != _active) {
          final prev = _active;
          _active = idx;
          // Next line in order glides; a seek or a jump scrolls.
          WidgetsBinding.instance.addPostFrameCallback((_) => _follow(idx, glide: idx == prev + 1));
        }
        final endOfSong = now.duration.inMilliseconds;
        return Stack(
          children: [
            Column(
              children: [
                actions,
                Expanded(
                  child: ClipRect(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: ListView.builder(
                        controller: _scroll,
                        padding: EdgeInsets.fromLTRB(Space.l, MediaQuery.sizeOf(context).height * 0.12, Space.l, MediaQuery.sizeOf(context).height * 0.6),
                        itemCount: l.lines.length,
                        itemBuilder: (context, i) {
                          final active = i == idx;
                          return KeyedSubtree(
                            key: _keys.putIfAbsent(i, GlobalKey.new),
                            child: _LyricLine(
                              text: l.lines[i].text,
                              style: style,
                              tint: t,
                              active: active,
                              distance: idx < 0 ? i + 1 : (i - idx).abs(),
                              past: i < idx,
                              progress: active ? lineProgress(l.lines, i, posMs, endOfSong) : (i < idx ? 1 : 0),
                              msLeft: active ? lineMsLeft(l.lines, i, posMs, endOfSong) : 0,
                              playing: now.playing,
                              shift: _shift,
                              shiftGen: _shiftGen,
                              delay: glideDelay(i, _shiftFrom),
                              onTap: () {
                                PlayerControls(ref).seek(Duration(milliseconds: l.lines[i].startMs));
                                _resume?.cancel();
                                setState(() => _userScrolledAt = null);
                                WidgetsBinding.instance.addPostFrameCallback((_) => _follow(i, glide: false));
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_userScrolledAt != null)
              Positioned(
                bottom: Space.xl,
                left: 0,
                right: 0,
                child: Center(
                  child: YButton(
                    label: 'Back to now',
                    compact: true,
                    onPressed: () {
                      setState(() => _userScrolledAt = null);
                      _follow(_active, glide: false);
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// When line [i] ends: the next line's start, or a few seconds after the
/// last one (capped at the song's end when known).
int lineEndMs(List<LyricLine> lines, int i, int songMs) {
  if (i + 1 < lines.length) return lines[i + 1].startMs;
  final guess = lines[i].startMs + 5000;
  return songMs > lines[i].startMs ? (songMs < guess ? songMs : guess) : guess;
}

/// How far through line [i] the song is, 0 to 1 (pure, unit-tested).
double lineProgress(List<LyricLine> lines, int i, int posMs, int songMs) {
  final start = lines[i].startMs;
  final span = lineEndMs(lines, i, songMs) - start;
  if (span <= 0) return 1;
  return ((posMs - start) / span).clamp(0.0, 1.0);
}

/// Time left on line [i] at [posMs].
int lineMsLeft(List<LyricLine> lines, int i, int posMs, int songMs) {
  final left = lineEndMs(lines, i, songMs) - posMs;
  return left < 0 ? 0 : left;
}

/// How long line [i] waits before following a glide that started at line
/// [from]: lines above move at once, the line before the new one first, and
/// each line below 55 ms after the one above it (capped).
Duration glideDelay(int i, int from) {
  final steps = (i - (from - 1)).clamp(0, 8);
  return Duration(milliseconds: steps * 55);
}

/// One lyric line. The current line fills with colour left to right as it
/// is sung; the rest dim with distance. When the list moves on, each line
/// springs from where it was, a beat after the one above.
class _LyricLine extends StatefulWidget {
  const _LyricLine({
    required this.text,
    required this.style,
    required this.tint,
    required this.active,
    required this.distance,
    required this.past,
    required this.progress,
    required this.msLeft,
    required this.playing,
    required this.shift,
    required this.shiftGen,
    required this.delay,
    required this.onTap,
  });
  final String text;
  final TextStyle style;
  final Tint tint;
  final bool active;
  final int distance;
  final bool past;
  final double progress;
  final int msLeft;
  final bool playing;
  final double shift;
  final int shiftGen;
  final Duration delay;
  final VoidCallback onTap;

  @override
  State<_LyricLine> createState() => _LyricLineState();
}

class _LyricLineState extends State<_LyricLine> with TickerProviderStateMixin {
  static const _glide = Duration(milliseconds: 680);
  bool _hover = false;
  late final AnimationController _sweep = AnimationController(vsync: this, value: widget.progress);
  late final AnimationController _move = AnimationController(vsync: this, value: 1, duration: _glide);
  Curve _moveCurve = YCurves.spring;
  double _from = 0;

  @override
  void initState() {
    super.initState();
    _syncSweep(force: true);
  }

  @override
  void didUpdateWidget(_LyricLine old) {
    super.didUpdateWidget(old);
    if (widget.shiftGen != old.shiftGen && !context.reduceMotion) {
      final total = _glide + widget.delay;
      _from = widget.shift;
      _moveCurve = Interval(widget.delay.inMilliseconds / total.inMilliseconds, 1, curve: YCurves.spring);
      _move
        ..duration = total
        ..value = 0;
      _move.forward();
    }
    _syncSweep(force: widget.active != old.active || widget.playing != old.playing);
  }

  void _syncSweep({bool force = false}) {
    if (!widget.active) {
      _sweep
        ..stop()
        ..value = widget.progress;
      return;
    }
    final drift = (_sweep.value - widget.progress).abs();
    if (!widget.playing) {
      _sweep
        ..stop()
        ..value = widget.progress;
      return;
    }
    if (force || drift > 0.04 || !_sweep.isAnimating) {
      _sweep.value = widget.progress;
      if (widget.msLeft > 0) _sweep.animateTo(1, duration: Duration(milliseconds: widget.msLeft));
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final t = widget.tint;
    final d = widget.distance;
    final opacity = active ? 1.0 : (_hover ? 0.8 : (widget.past ? 0.32 : (d == 1 ? 0.6 : 0.42)));
    final instrumental = widget.text.trim().isEmpty;
    final dur = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 560);
    return Semantics(
      button: true,
      label: instrumental ? 'Instrumental' : widget.text,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _move,
            builder: (_, child) => Transform.translate(offset: Offset(0, _from * (1 - _moveCurve.transform(_move.value))), child: child),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s + 2),
              // No per-line blur: each is a blur pass Impeller redoes every
              // frame, and a page of them made the lyrics stutter.
              child: AnimatedScale(
                scale: active ? 1 : 0.965,
                alignment: Alignment.centerLeft,
                duration: dur,
                curve: YCurves.spring,
                child: AnimatedOpacity(
                  opacity: opacity,
                  duration: dur,
                  curve: Curves.easeOutCubic,
                  child: ExcludeSemantics(
                    child: _SweepText(
                      text: instrumental ? '•  •  •' : widget.text,
                      style: widget.style,
                      color: t.text1,
                      sweep: _sweep,
                      active: active,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text painted twice: dim, then bright up to [sweep] of the way through
/// its wrapped lines, so a long line fills row by row as it is sung.
class _SweepText extends StatefulWidget {
  const _SweepText({required this.text, required this.style, required this.color, required this.sweep, required this.active});
  final String text;
  final TextStyle style;
  final Color color;
  final Animation<double> sweep;
  final bool active;

  @override
  State<_SweepText> createState() => _SweepTextState();
}

class _SweepTextState extends State<_SweepText> {
  TextPainter? _dim;
  TextPainter? _bright;
  List<LineMetrics> _rows = const [];
  Object? _key;

  @override
  void dispose() {
    _dim?.dispose();
    _bright?.dispose();
    super.dispose();
  }

  TextPainter _painter(Color color, TextScaler scaler, double width) => TextPainter(
    text: TextSpan(
      text: widget.text,
      style: widget.style.copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout(maxWidth: width);

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (_, box) {
        final key = (widget.text, widget.style, widget.color, scaler, box.maxWidth);
        if (key != _key) {
          _key = key;
          _dim?.dispose();
          _bright?.dispose();
          _dim = _painter(widget.color.withValues(alpha: 0.42), scaler, box.maxWidth);
          _bright = _painter(widget.color, scaler, box.maxWidth);
          _rows = _bright!.computeLineMetrics();
        }
        final dim = _dim!;
        return CustomPaint(
          size: dim.size,
          painter: _SweepPainter(dim: dim, bright: _bright!, rows: _rows, sweep: widget.sweep, active: widget.active),
        );
      },
    );
  }
}

class _SweepPainter extends CustomPainter {
  _SweepPainter({required this.dim, required this.bright, required this.rows, required this.sweep, required this.active}) : super(repaint: sweep);
  final TextPainter dim;
  final TextPainter bright;
  final List<LineMetrics> rows;
  final Animation<double> sweep;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    // Lines that aren't being sung are drawn whole; the row dims them.
    if (!active) {
      bright.paint(canvas, Offset.zero);
      return;
    }
    dim.paint(canvas, Offset.zero);
    final total = rows.fold<double>(0, (a, m) => a + m.width);
    var left = sweep.value * total;
    if (left <= 0) return;
    final clip = Path();
    for (final m in rows) {
      if (left <= 0) break;
      final w = left < m.width ? left : m.width;
      final top = m.baseline - m.ascent;
      clip.addRect(Rect.fromLTWH(m.left - 2, top - 2, w + 2, m.height + 4));
      left -= m.width;
    }
    canvas
      ..save()
      ..clipPath(clip);
    bright.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.dim != dim || old.bright != bright || old.active != active || old.sweep != sweep;
}

class _LyricsActions extends ConsumerWidget {
  const _LyricsActions({required this.track, required this.lyrics, required this.tint});
  final Track track;
  final Lyrics lyrics;
  final Tint tint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(servicesProvider);
    final text = lyrics.synced ? lyrics.lines.map((l) => l.text).join('\n') : (lyrics.plain ?? '');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.s),
      child: Row(
        children: [
          const SizedBox(width: Space.m),
          Expanded(
            child: Text(
              lyrics.userEdited ? 'Your version' : 'Lyrics from ${lyrics.provider}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.footnote.copyWith(color: tint.text2),
            ),
          ),
          YIconButton(
            icon: YIcons.copy,
            label: 'Copy',
            size: 20,
            color: tint.text2,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              showToast('Lyrics copied');
            },
          ),
          YIconButton(icon: YIcons.edit, label: 'Edit', size: 20, color: tint.text2, onPressed: () => openLyricsEditor(context, ref, track, lyrics)),
          YIconButton(
            icon: YIcons.refresh,
            label: 'Refetch',
            size: 20,
            color: tint.text2,
            onPressed: () async {
              await s.lyrics.forTrack(track, refresh: true);
              ref.invalidate(lyricsProvider(track));
            },
          ),
          YIconButton(
            icon: YIcons.textSize,
            label: 'Text size',
            size: 20,
            color: tint.text2,
            onPressed: () {
              final cur = s.settings.get(Settings.lyricsSize);
              s.settings.set(Settings.lyricsSize, switch (cur) {
                's' => 'm',
                'm' => 'l',
                _ => 's',
              });
            },
          ),
        ],
      ),
    );
  }
}

class _NoLyrics extends ConsumerWidget {
  const _NoLyrics({required this.track, required this.tint, required this.onRetry});
  final Track track;
  final Tint tint;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Space.x3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(YIcons.lyrics, size: 40, color: tint.text2),
          const SizedBox(height: Space.l),
          Text('No lyrics found for this song.', style: TypeScale.body.copyWith(color: tint.text2)),
          const SizedBox(height: Space.xl),
          Wrap(
            spacing: Space.s,
            children: [
              YButton(
                label: 'Search again',
                kind: YButtonKind.secondary,
                onPressed: () async {
                  await ref.read(servicesProvider).lyrics.forTrack(track, refresh: true);
                  onRetry();
                },
              ),
              YButton(label: 'Add lyrics', kind: YButtonKind.secondary, onPressed: () => openLyricsEditor(context, ref, track, null)),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> openLyricsEditor(BuildContext context, WidgetRef ref, Track t, Lyrics? current) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => LyricsEditor(track: t, initial: current),
  ),
);

/// Plain/LRC editor with tap-to-stamp Sync mode and ±0.1 s nudges.
class LyricsEditor extends ConsumerStatefulWidget {
  const LyricsEditor({required this.track, this.initial, super.key});
  final Track track;
  final Lyrics? initial;

  @override
  ConsumerState<LyricsEditor> createState() => _LyricsEditorState();
}

class _LyricsEditorState extends ConsumerState<LyricsEditor> {
  late final _text = TextEditingController(text: widget.initial == null ? '' : (widget.initial!.synced ? toLrc(widget.initial!.lines) : widget.initial!.plain ?? ''));
  bool _syncMode = false;
  List<String> _lines = [];
  List<int?> _stamps = [];
  int _next = 0;

  void _enterSync() {
    final raw = _text.text;
    final parsed = looksLikeLrc(raw) ? parseLrc(raw) : null;
    _lines = parsed?.map((l) => l.text).toList() ?? raw.split('\n').where((l) => l.trim().isNotEmpty).toList();
    _stamps = parsed?.map<int?>((l) => l.startMs).toList() ?? List.filled(_lines.length, null);
    _next = 0;
    setState(() => _syncMode = true);
  }

  void _stamp() {
    if (_next >= _lines.length) return;
    final pos = ref.read(servicesProvider).player.position.position.inMilliseconds;
    setState(() => _stamps[_next++] = pos);
  }

  String _result() {
    if (!_syncMode) return _text.text;
    final out = <LyricLine>[
      for (var i = 0; i < _lines.length; i++)
        if (_stamps[i] != null) LyricLine(_stamps[i]!, _lines[i]),
    ];
    return out.length == _lines.length ? toLrc(out) : _lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit lyrics',
          style: TypeScale.headline.copyWith(color: c.text1, fontWeight: FontWeight.w800),
        ),
        actions: [
          if (widget.initial?.userEdited ?? false)
            YButton(
              label: 'Restore original',
              kind: YButtonKind.tertiary,
              compact: true,
              onPressed: () async {
                await s.lyrics.restoreOriginal(widget.track);
                ref.invalidate(lyricsProvider(widget.track));
                if (context.mounted) Navigator.pop(context);
              },
            ),
          Padding(
            padding: const EdgeInsets.only(left: Space.xs, right: Space.m),
            child: YButton(
              label: 'Save',
              compact: true,
              onPressed: () async {
                await s.lyrics.saveEdit(widget.track, _result());
                ref.invalidate(lyricsProvider(widget.track));
                if (context.mounted) Navigator.pop(context);
                showToast('Lyrics saved');
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.l),
          child: Column(
            children: [
              SegmentedTabs(
                labels: const ['Text', 'Sync'],
                index: _syncMode ? 1 : 0,
                onChanged: (i) => i == 1
                    ? _enterSync()
                    : setState(() {
                        _text.text = _result();
                        _syncMode = false;
                      }),
              ),
              const SizedBox(height: Space.l),
              if (!_syncMode)
                Expanded(
                  child: TextField(
                    controller: _text,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(hintText: 'Paste plain lyrics or LRC ([mm:ss.xx] line)'),
                  ),
                )
              else ...[
                Text('Play the song and tap the button as each line starts.', style: TypeScale.subhead.copyWith(color: c.text2)),
                const SizedBox(height: Space.m),
                Expanded(
                  child: ListView.builder(
                    itemCount: _lines.length,
                    itemBuilder: (_, i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 2),
                      decoration: BoxDecoration(color: i == _next ? c.text1.withValues(alpha: 0.08) : Colors.transparent, borderRadius: BorderRadius.circular(Radii.control)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(Radii.control),
                        onTap: () => setState(() => _next = i),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 72,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: Space.m),
                                  child: Text(
                                    _stamps[i] == null ? '–' : formatClock(Duration(milliseconds: _stamps[i]!)),
                                    style: TypeScale.time.copyWith(color: _stamps[i] == null ? c.text3 : c.accentText),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: Space.s),
                                  child: Text(
                                    _lines[i],
                                    style: TypeScale.body.copyWith(color: c.text1, fontWeight: i == _next ? FontWeight.w700 : FontWeight.w400),
                                  ),
                                ),
                              ),
                              if (_stamps[i] != null) ...[
                                YIconButton(icon: YIcons.chevronLeft, label: 'Earlier by 0.1 seconds', size: 18, onPressed: () => setState(() => _stamps[i] = (_stamps[i]! - 100).clamp(0, 1 << 31))),
                                YIconButton(icon: YIcons.chevronRight, label: 'Later by 0.1 seconds', size: 18, onPressed: () => setState(() => _stamps[i] = _stamps[i]! + 100)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.m),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: YButton(label: _next < _lines.length ? 'Tap: line ${_next + 1} starts' : 'All lines stamped', onPressed: _next < _lines.length ? _stamp : null),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
