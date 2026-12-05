import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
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

/// Synced/plain lyrics (spec 03 §9.3), Apple Music style: big bold lines,
/// the current one bright with a soft glow held near the top, the rest
/// dimmed and softly blurred by distance. Tap a line to jump there; manual
/// scrolling sharpens everything and pauses follow for 4 s ("Back to now").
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

  @override
  void dispose() {
    _resume?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _follow(int i) {
    if (_userScrolledAt != null) return;
    final ctx = _keys[i]?.currentContext;
    if (ctx == null) return;
    _programmatic = true;
    unawaited(
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.22,
        duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 750),
        curve: Curves.easeOutCubic,
      ).whenComplete(() => _programmatic = false),
    );
  }

  bool _onScroll(ScrollNotification n) {
    if (n is UserScrollNotification && !_programmatic) {
      setState(() => _userScrolledAt = DateTime.now());
      _resume?.cancel();
      _resume = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _userScrolledAt = null);
        _follow(_active);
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
    final style = base.copyWith(fontSize: base.fontSize! * scale, fontWeight: FontWeight.w800, letterSpacing: -0.4, height: 1.22);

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
        final idx = activeLineIndex(l.lines, pos.inMilliseconds);
        if (idx != _active) {
          _active = idx;
          WidgetsBinding.instance.addPostFrameCallback((_) => _follow(idx));
        }
        return Stack(
          children: [
            Column(
              children: [
                actions,
                Expanded(
                  child: ShaderMask(
                    // Lines fade in and out at the edges instead of being cut.
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                      stops: [0, 0.07, 0.82, 1],
                    ).createShader(r),
                    blendMode: BlendMode.dstIn,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: ListView.builder(
                        controller: _scroll,
                        padding: EdgeInsets.fromLTRB(Space.l, MediaQuery.sizeOf(context).height * 0.12, Space.l, MediaQuery.sizeOf(context).height * 0.6),
                        itemCount: l.lines.length,
                        itemBuilder: (context, i) => KeyedSubtree(
                          key: _keys.putIfAbsent(i, GlobalKey.new),
                          child: _LyricLine(
                            text: l.lines[i].text,
                            style: style,
                            tint: t,
                            active: i == idx,
                            distance: idx < 0 ? i : (i - idx).abs(),
                            past: i < idx,
                            sharp: _userScrolledAt != null,
                            onTap: () {
                              PlayerControls(ref).seek(Duration(milliseconds: l.lines[i].startMs));
                              _resume?.cancel();
                              setState(() => _userScrolledAt = null);
                              WidgetsBinding.instance.addPostFrameCallback((_) => _follow(i));
                            },
                          ),
                        ),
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
                      _follow(_active);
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

/// One lyric line. Distance from the current line sets its dimming and
/// blur; changes animate together so the focus glides down the song.
class _LyricLine extends StatefulWidget {
  const _LyricLine({required this.text, required this.style, required this.tint, required this.active, required this.distance, required this.past, required this.sharp, required this.onTap});
  final String text;
  final TextStyle style;
  final Tint tint;
  final bool active;
  final int distance;
  final bool past;

  /// While the user scrolls, nothing is blurred so every line is readable.
  final bool sharp;
  final VoidCallback onTap;

  @override
  State<_LyricLine> createState() => _LyricLineState();
}

class _LyricLineState extends State<_LyricLine> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final t = widget.tint;
    final focus = active || _hover;
    final opacity = active ? 1.0 : (_hover ? 0.75 : (widget.distance == 0 ? 0.6 : (widget.past ? 0.28 : 0.36)));
    final blur = focus || widget.sharp || context.reduceMotion ? 0.0 : (0.7 * widget.distance).clamp(0.0, 2.6);
    final instrumental = widget.text.trim().isEmpty;
    final dur = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 520);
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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s + 2),
            decoration: BoxDecoration(
              color: _hover && !active ? Colors.white.withValues(alpha: 0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.card),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: blur),
              duration: dur,
              curve: Curves.easeOutCubic,
              builder: (_, b, child) => b < 0.05
                  ? child!
                  : ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: b, sigmaY: b),
                      child: child,
                    ),
              child: AnimatedScale(
                scale: active ? 1 : 0.965,
                alignment: Alignment.centerLeft,
                duration: dur,
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: opacity,
                  duration: dur,
                  curve: Curves.easeOutCubic,
                  child: AnimatedDefaultTextStyle(
                    duration: dur,
                    style: widget.style.copyWith(
                      color: t.text1,
                      shadows: active
                          ? [Shadow(color: t.text1.withValues(alpha: 0.55), blurRadius: 22), Shadow(color: t.text1.withValues(alpha: 0.25), blurRadius: 6)]
                          : const [Shadow(color: Color(0x00FFFFFF), blurRadius: 22), Shadow(color: Color(0x00FFFFFF), blurRadius: 6)],
                    ),
                    child: Text(instrumental ? '•  •  •' : widget.text),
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
        title: Text('Edit lyrics', style: TypeScale.headline),
        actions: [
          if (widget.initial?.userEdited ?? false)
            TextButton(
              onPressed: () async {
                await s.lyrics.restoreOriginal(widget.track);
                ref.invalidate(lyricsProvider(widget.track));
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Restore original'),
            ),
          TextButton(
            onPressed: () async {
              await s.lyrics.saveEdit(widget.track, _result());
              ref.invalidate(lyricsProvider(widget.track));
              if (context.mounted) Navigator.pop(context);
              showToast('Lyrics saved');
            },
            child: const Text('Save'),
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
                    itemBuilder: (_, i) => ListTile(
                      selected: i == _next,
                      leading: SizedBox(
                        width: 64,
                        child: Text(
                          _stamps[i] == null ? '–' : formatClock(Duration(milliseconds: _stamps[i]!)),
                          style: TypeScale.time.copyWith(color: c.text2),
                        ),
                      ),
                      title: Text(_lines[i], style: TypeScale.body.copyWith(color: c.text1)),
                      onTap: () => setState(() => _next = i),
                      trailing: _stamps[i] == null
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                YIconButton(icon: YIcons.chevronLeft, label: 'Earlier by 0.1 seconds', size: 18, onPressed: () => setState(() => _stamps[i] = (_stamps[i]! - 100).clamp(0, 1 << 31))),
                                YIconButton(icon: YIcons.chevronRight, label: 'Later by 0.1 seconds', size: 18, onPressed: () => setState(() => _stamps[i] = _stamps[i]! + 100)),
                              ],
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
