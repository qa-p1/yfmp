import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tint.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/lyrics/lrc.dart';
import '../common/credits.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import 'controls.dart';
import 'devices_sheet.dart';
import 'living_backdrop.dart';
import 'lyrics_view.dart';
import 'play_error.dart';
import 'queue_view.dart';
import 'studio.dart';
import 'swipe_art.dart';

/// The current cover's immersive tint (always dark, white text).
final Provider<Tint> playerTintProvider = Provider<Tint>((ref) {
  final art = ref.watch(nowPlayingProvider.select((n) => n.art));
  ref.watch(settingsTickProvider);
  final on = ref.read(servicesProvider).settings.get(Settings.coverTint);
  final p = art == null || !on ? null : ref.watch(paletteProvider(art)).value;
  return Tint.immersive(p);
});

/// The blurred cover with the tint's wash on top, under a dark theme so
/// every control inside reads light-on-dark even in light mode. With cover
/// tinting off it's a plain dark surface.
class ImmersiveSurface extends ConsumerWidget {
  const ImmersiveSurface({required this.tint, required this.child, this.animate = true, super.key});
  final Tint tint;
  final Widget child;
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final art = ref.watch(nowPlayingProvider.select((n) => n.art));
    ref.watch(settingsTickProvider);
    final settings = ref.read(servicesProvider).settings;
    final on = settings.get(Settings.coverTint);
    final theme = context.colors.brightness == Brightness.dark ? Theme.of(context) : buildTheme(YColors.dark(AccentChoice.byName(settings.get(Settings.accent))));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: theme,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (on) BlurredArt(url: art, base: tint.bottom) else ColoredBox(color: tint.bottom),
            // A flat wash: alpha gradients band into hard steps on Impeller.
            ColoredBox(color: tint.bottom.withValues(alpha: 0.5)),
            if (on && animate) LivingBackdrop(colors: [tint.accent, tint.top, Color.lerp(tint.accent, tint.bottom, 0.4)!], base: tint.bottom, animate: !context.reduceMotion),
            child,
          ],
        ),
      ),
    );
  }
}

class AnimatedTint extends StatelessWidget {
  const AnimatedTint({required this.tint, required this.builder, super.key});
  final Tint tint;
  final Widget Function(BuildContext, Tint) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Tint>(
    tween: TintTween(begin: tint, end: tint),
    duration: context.reduceMotion ? Duration.zero : Motion.player,
    curve: Motion.standardCurve,
    builder: (context, t, _) => builder(context, t),
  );
}

enum PlayerView { nowPlaying, lyrics, queue }

/// Full player (spec 03 §9.2): tinted background, artwork that shrinks when
/// paused, controls, and the Studio/Lyrics/Queue/Devices row.
class FullPlayerPage extends ConsumerStatefulWidget {
  const FullPlayerPage({this.initial = PlayerView.nowPlaying, super.key});
  final PlayerView initial;

  @override
  ConsumerState<FullPlayerPage> createState() => _FullPlayerPageState();
}

class _FullPlayerPageState extends ConsumerState<FullPlayerPage> with SingleTickerProviderStateMixin {
  late PlayerView _view = widget.initial;
  // How far the player has been pulled down, in pixels.
  late final AnimationController _drag = AnimationController.unbounded(vsync: this);
  bool _closing = false;

  void _close() {
    if (_closing) return;
    setState(() => _closing = true);
    context.popIfCurrent();
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  Future<void> _release(double velocity, double height) async {
    if (_drag.value > height * 0.22 || velocity > 700) {
      // On its way down the player passes over the mini player; a tap there
      // must reach the mini player, not this page's artist or album link.
      setState(() => _closing = true);
      await _drag.springTo(height, spring: YSprings.smooth, velocity: velocity, reduceMotion: context.reduceMotion);
      if (mounted) context.popIfCurrent();
    } else {
      await _drag.springTo(0, spring: YSprings.snappy, velocity: velocity, reduceMotion: context.reduceMotion);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tint = ref.watch(playerTintProvider);
    final size = MediaQuery.sizeOf(context);
    final twoCol = size.width >= Layout.compactMax && size.width > size.height;
    return AnimatedTint(
      tint: tint,
      builder: (context, t) => GestureDetector(
        onVerticalDragStart: _view == PlayerView.nowPlaying ? (_) => _drag.stop() : null,
        onVerticalDragUpdate: _view == PlayerView.nowPlaying ? (d) => _drag.value = (_drag.value + d.delta.dy).clamp(0, size.height) : null,
        onVerticalDragEnd: _view == PlayerView.nowPlaying ? (d) => _release(d.primaryVelocity ?? 0, size.height) : null,
        child: IgnorePointer(
          ignoring: _closing,
          child: AnimatedBuilder(
            animation: _drag,
            builder: (context, child) {
              // Pulled down, the player becomes a card: it rounds and shrinks a little.
              final f = (_drag.value / size.height).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(0, _drag.value),
                child: Transform.scale(
                  scale: 1 - f * 0.06,
                  alignment: Alignment.topCenter,
                  child: ClipRRect(borderRadius: BorderRadius.circular(f == 0 ? 0 : Radii.sheet * (0.6 + f)), child: child),
                ),
              );
            },
            child: Scaffold(
              backgroundColor: t.bottom,
              body: ImmersiveSurface(
                tint: t,
                child: SafeArea(
                  child: Column(
                    children: [
                      _TopBar(tint: t, onClose: _close),
                      Expanded(
                        child: twoCol
                            ? Row(
                                children: [
                                  Expanded(child: _NowPlaying(tint: t, compactArt: false)),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: Space.l),
                                          child: SegmentedTabs(
                                            background: Colors.white.withValues(alpha: 0.10),
                                            thumb: Colors.white.withValues(alpha: 0.20),
                                            labels: const ['Lyrics', 'Queue'],
                                            index: _view == PlayerView.queue ? 1 : 0,
                                            onChanged: (i) => setState(() => _view = i == 1 ? PlayerView.queue : PlayerView.lyrics),
                                          ),
                                        ),
                                        Expanded(
                                          child: _view == PlayerView.queue ? QueueView(tint: t) : LyricsView(tint: t),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : switch (_view) {
                                PlayerView.nowPlaying => _NowPlaying(tint: t, onLyrics: () => setState(() => _view = PlayerView.lyrics), onQueue: () => setState(() => _view = PlayerView.queue)),
                                PlayerView.lyrics => Column(
                                  children: [
                                    MiniNowPlayingHeader(tint: t),
                                    Expanded(child: LyricsView(tint: t)),
                                    _CompactControls(tint: t, onBack: () => setState(() => _view = PlayerView.nowPlaying)),
                                  ],
                                ),
                                PlayerView.queue => Column(
                                  children: [
                                    Expanded(child: QueueView(tint: t)),
                                    _CompactControls(tint: t, onBack: () => setState(() => _view = PlayerView.nowPlaying)),
                                  ],
                                ),
                              },
                      ),
                    ],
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

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.tint, required this.onClose});
  final Tint tint;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(playbackProvider).value;
    final ctx = st?.context;
    return Row(
      children: [
        YIconButton(icon: YIcons.chevronDown, label: 'Close player', color: tint.text1, onPressed: onClose),
        Expanded(
          child: GestureDetector(
            onTap: ctx == null ? null : contextOpener(context, ctx, isMix: ref.watch(mixesProvider).value?.any((m) => m.id == ctx.id) ?? false),
            child: Column(
              children: [
                Text(
                  'Playing from ${_ctxLabel(ctx)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.footnote.copyWith(color: tint.text2),
                ),
                if (ctx != null)
                  Text(
                    ctx.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.subhead.copyWith(color: tint.text1, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ),
        YIconButton(
          icon: YIcons.more,
          label: 'More',
          color: tint.text1,
          onPressed: () {
            final t = st?.track;
            if (t != null) showTrackMenu(context, ref, t);
          },
        ),
      ],
    );
  }

  static String _ctxLabel(QueueContext? c) => switch (c?.type) {
    'album' => 'Album',
    'playlist' || 'ytplaylist' => 'Playlist',
    'artist' => 'Artist',
    'mix' when c!.id.startsWith('insights') => 'Insights',
    'mix' => 'Mix',
    'home' => 'Home',
    'chart' => 'Chart',
    'radio' => 'Radio',
    'search' => 'Search',
    'liked' => 'Liked songs',
    'history' => 'History',
    'downloads' => 'Downloads',
    _ => 'your music',
  };
}

/// The page a "Playing from" line leads to, or null when there's none
/// (Home sections, search, the queue). A mix only opens while it's one of
/// today's mixes; Quick picks and Insights lists aren't pages.
VoidCallback? contextOpener(BuildContext context, QueueContext c, {required bool isMix}) => switch (c.type) {
  'album' => () => context.openAlbum(c.id),
  'playlist' => () => context.openPlaylist(c.id),
  'ytplaylist' => () => context.openRemotePlaylist(c.id),
  'artist' => () => context.openArtist(c.id),
  'mix' when isMix => () => context.openMix(c.id),
  'chart' => () => context.openChart(c.id.replaceFirst('chart:', '')),
  'liked' when c.id == 'liked' => () => context.openSmart('liked'),
  'downloads' => () => context.openSmart('downloaded'),
  'history' => () => context.openSmart('recent'),
  _ => null,
};

class _NowPlaying extends ConsumerWidget {
  const _NowPlaying({required this.tint, this.onLyrics, this.onQueue, this.compactArt = true});
  final Tint tint;
  final VoidCallback? onLyrics;
  final VoidCallback? onQueue;
  final bool compactArt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final np = ref.watch(nowPlayingProvider);
    final st = ref.watch(playbackProvider).value;
    final controls = PlayerControls(ref);
    final liked = ref.watch(likedIdsProvider.select((s) => s.value?.contains(np.trackId) ?? false));
    final t = tint;
    final remote = np.remoteName != null;
    return LayoutBuilder(
      builder: (context, box) {
        final artSize = (box.maxWidth - 48).clamp(120.0, 420.0).clamp(0.0, box.maxHeight - 330);
        final tall = box.maxHeight >= 800 - 120;
        final scale = np.playing || context.reduceMotion ? 1.0 : 0.86;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: Space.xxl),
          child: Column(
            children: [
              const SizedBox(height: Space.l),
              SwipeArt(
                trackKey: np.trackId,
                onNext: controls.next,
                onPrevious: controls.previous,
                child: AnimatedScale(
                  scale: scale,
                  duration: const Duration(milliseconds: 600),
                  curve: YCurves.spring,
                  child: Hero(
                    tag: 'player-art',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.artLarge),
                        boxShadow: np.playing
                            ? [
                                BoxShadow(
                                  offset: const Offset(0, 18),
                                  blurRadius: 44,
                                  color: Colors.black.withValues(alpha: 0.45),
                                ),
                              ]
                            : null,
                      ),
                      child: ArtworkImage(url: np.art, size: artSize, radius: Radii.artLarge),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.xxl),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        final tr = st?.track;
                        if (tr?.albumId != null && !tr!.isLocal) context.openAlbum(tr.albumId!);
                      },
                      child: AnimatedSwitcher(
                        duration: context.reduceMotion ? Duration.zero : Motion.standard,
                        switchInCurve: Motion.standardCurve,
                        switchOutCurve: Motion.exitCurve,
                        layoutBuilder: (current, previous) => Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Column(
                          key: ValueKey(np.trackId),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              np.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TypeScale.title2.copyWith(color: t.text1, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                            ),
                            if (remote || np.track == null)
                              Text(
                                remote ? '${np.artist} · Playing on ${np.remoteName}' : np.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TypeScale.headline.copyWith(color: t.text2, fontWeight: FontWeight.w500),
                              )
                            else
                              CreditLine(
                                underlined: true,
                                track: np.track!,
                                style: TypeScale.headline.copyWith(color: t.text2, fontWeight: FontWeight.w500),
                                linkColor: t.text1,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (st?.track != null && !remote)
                    YIconButton(
                      icon: liked ? YIcons.liked : YIcons.like,
                      label: liked ? 'Unlike' : 'Like',
                      haptic: true,
                      size: 28,
                      color: liked ? t.accent : t.text1,
                      onPressed: () => ref.read(servicesProvider).library.setLiked(st!.track!, !liked),
                    ),
                ],
              ),
              const SizedBox(height: Space.l),
              _LiveProgress(
                duration: np.duration,
                onSeek: controls.seek,
                color: t.text1,
                trackColor: t.text1.withValues(alpha: 0.2),
                loopA: st?.loopA,
                loopB: st?.loopB,
              ),
              if (!remote && st?.error != null) PlayErrorBar(message: userMessage(st!.error!), color: t.text1, onRetry: controls.retry, onSkip: controls.next),
              const SizedBox(height: Space.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  YIconButton(
                    icon: YIcons.shuffle,
                    label: 'Shuffle',
                    size: 26,
                    selected: st?.shuffle ?? false,
                    color: (st?.shuffle ?? false) ? t.accent : t.text2,
                    onPressed: () => controls.shuffle(!(st?.shuffle ?? false)),
                  ),
                  YIconButton(icon: YIcons.previous, label: 'Previous', size: 38, color: t.text1, onPressed: controls.previous),
                  _TintPlayButton(tint: t, playing: np.playing, buffering: np.buffering, onPressed: controls.toggle),
                  YIconButton(icon: YIcons.next, label: 'Next', size: 38, color: t.text1, onPressed: controls.next),
                  YIconButton(
                    icon: st?.repeat == RepeatMode.one ? YIcons.repeatOne : YIcons.repeat,
                    label: 'Repeat',
                    size: 26,
                    color: st?.repeat == RepeatMode.off || st == null ? t.text2 : t.accent,
                    onPressed: controls.cycleRepeat,
                  ),
                ],
              ),
              const SizedBox(height: Space.l),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _LabeledIcon(icon: st?.sleepAt != null || (st?.sleepAtEndOfTrack ?? false) ? YIcons.sleepActive : YIcons.studio, label: 'Studio', tint: t, onTap: () => showStudioSheet(context)),
                  if (onLyrics != null) _LabeledIcon(icon: YIcons.lyrics, label: 'Lyrics', tint: t, onTap: onLyrics!),
                  if (onQueue != null) _LabeledIcon(icon: YIcons.queue, label: 'Queue', tint: t, onTap: onQueue!),
                  _LabeledIcon(icon: remote ? YIcons.devicesActive : YIcons.devices, label: 'Devices', tint: t, active: remote, onTap: () => showDevicesSheet(context)),
                ],
              ),
              if (tall && onLyrics != null) _LyricsPreview(tint: t, onTap: onLyrics!),
              const SizedBox(height: Space.xl),
            ],
          ),
        );
      },
    );
  }
}

/// The big white play button: it sinks a little under the finger and
/// springs back.
class _TintPlayButton extends StatefulWidget {
  const _TintPlayButton({required this.tint, required this.playing, required this.buffering, required this.onPressed, this.size = 76});
  final Tint tint;
  final bool playing;
  final bool buffering;
  final VoidCallback onPressed;
  final double size;

  @override
  State<_TintPlayButton> createState() => _TintPlayButtonState();
}

class _TintPlayButtonState extends State<_TintPlayButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF0F0D15);
    final d = widget.size;
    return Semantics(
      button: true,
      label: widget.playing ? 'Pause' : 'Play',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.9 : 1,
          duration: const Duration(milliseconds: 380),
          curve: YCurves.spring,
          child: Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              color: widget.tint.text1,
              shape: BoxShape.circle,
              boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: a,
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: Icon(widget.playing ? YIcons.pause : YIcons.play, key: ValueKey(widget.playing), size: d * 0.46, color: ink),
                ),
                if (widget.buffering)
                  SizedBox.square(
                    dimension: d - 6,
                    child: const CircularProgressIndicator(strokeWidth: 2, color: Color(0x990F0D15)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledIcon extends StatelessWidget {
  const _LabeledIcon({required this.icon, required this.label, required this.tint, required this.onTap, this.active = false});
  final IconData icon;
  final String label;
  final Tint tint;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(Radii.control),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
        child: Column(
          children: [
            Icon(icon, size: 24, color: active ? tint.accent : tint.text1),
            const SizedBox(height: 2),
            ExcludeSemantics(
              child: Text(label, style: TypeScale.micro.copyWith(color: tint.text2)),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Next two lyric lines under the controls on tall phones.
class _LyricsPreview extends ConsumerWidget {
  const _LyricsPreview({required this.tint, required this.onTap});
  final Tint tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);
    if (track == null) return const SizedBox.shrink();
    final l = ref.watch(lyricsProvider(track)).value;
    if (l == null || !l.synced) return const SizedBox.shrink();
    final pos = ref.watch(nowPositionProvider).value?.$1 ?? Duration.zero;
    final i = activeLineIndex(l.lines, pos.inMilliseconds);
    final lines = l.lines.skip(i < 0 ? 0 : i).take(2).map((e) => e.text).where((e) => e.isNotEmpty).toList();
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Space.xl),
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lyrics',
                  style: TypeScale.footnote.copyWith(color: tint.text2, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: Space.xs),
                AnimatedSwitcher(
                  duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 420),
                  switchInCurve: YCurves.glide,
                  layoutBuilder: (current, previous) => Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, 0.35), end: Offset.zero).animate(a),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(i),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (n, line) in lines.indexed)
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TypeScale.headline.copyWith(color: n == 0 ? tint.text1 : tint.text2, fontSize: n == 0 ? 19 : 16, fontWeight: FontWeight.w800, height: 1.25),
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

class _CompactControls extends ConsumerWidget {
  const _CompactControls({required this.tint, required this.onBack});
  final Tint tint;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final np = ref.watch(nowPlayingProvider);
    final controls = PlayerControls(ref);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.s),
      child: Column(
        children: [
          _LiveProgress(duration: np.duration, onSeek: controls.seek, color: tint.accent, trackColor: tint.text1.withValues(alpha: 0.2), showTimes: false),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              YIconButton(icon: YIcons.chevronDown, label: 'Back to now playing', color: tint.text1, onPressed: onBack),
              YIconButton(icon: YIcons.previous, label: 'Previous', color: tint.text1, onPressed: controls.previous),
              _TintPlayButton(tint: tint, playing: np.playing, buffering: np.buffering, onPressed: controls.toggle, size: 60),
              YIconButton(icon: YIcons.next, label: 'Next', color: tint.text1, onPressed: controls.next),
              YIconButton(icon: YIcons.studio, label: 'Studio', color: tint.text1, onPressed: () => showStudioSheet(context)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Desktop right panel: Now playing / Lyrics / Queue / Studio tabs.
class RightPanel extends ConsumerWidget {
  const RightPanel({required this.tab, required this.onTab, super.key});
  final String tab;
  final ValueChanged<String> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tint = ref.watch(playerTintProvider);
    const tabs = ['now', 'lyrics', 'queue', 'studio'];
    return AnimatedTint(
      tint: tint,
      builder: (context, t) => ImmersiveSurface(
        tint: t,
        animate: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(Space.m),
              child: SegmentedTabs(
                background: Colors.white.withValues(alpha: 0.10),
                thumb: Colors.white.withValues(alpha: 0.20),
                labels: const ['Playing', 'Lyrics', 'Queue', 'Studio'],
                index: tabs.indexOf(tab).clamp(0, 3),
                onChanged: (i) => onTab(tabs[i]),
              ),
            ),
            Expanded(
              child: switch (tab) {
                'lyrics' => LyricsView(tint: t),
                'queue' => QueueView(tint: t),
                'studio' => const StudioPanel(),
                _ => _PanelNowPlaying(tint: t),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelNowPlaying extends ConsumerWidget {
  const _PanelNowPlaying({required this.tint});
  final Tint tint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final np = ref.watch(nowPlayingProvider);
    final s = ref.read(servicesProvider);
    ref.watch(playbackProvider.select((x) => x.value?.queueVersion));
    final next = s.player.queue.upcoming.firstOrNull?.track;
    return ListView(
      padding: const EdgeInsets.all(Space.l),
      children: [
        ArtworkImage(url: np.art, size: 308, radius: Radii.artLarge),
        const SizedBox(height: Space.l),
        Text(
          np.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TypeScale.title2.copyWith(color: tint.text1, fontWeight: FontWeight.w800),
        ),
        if (np.track == null)
          Text(
            np.artist,
            style: TypeScale.headline.copyWith(color: tint.text2, fontWeight: FontWeight.w500),
          )
        else
          CreditLine(
            underlined: true,
            track: np.track!,
            maxLines: 2,
            style: TypeScale.headline.copyWith(color: tint.text2, fontWeight: FontWeight.w500),
            linkColor: tint.text1,
          ),
        if (next != null) ...[
          const SizedBox(height: Space.xl),
          Text('Next up', style: TypeScale.footnote.copyWith(color: tint.text2)),
          const SizedBox(height: Space.s),
          Row(
            children: [
              ArtworkImage(url: next.artworkUrl, size: 40),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      next.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.copyWith(color: tint.text1),
                    ),
                    CreditLine(
                      underlined: true,
                      track: next,
                      style: TypeScale.subhead.copyWith(color: tint.text2),
                      linkColor: tint.text1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (np.trackId != null) ...[
          const SizedBox(height: Space.xl),
          SizedBox(
            height: 220,
            child: _LyricsPreview(tint: tint, onTap: () {}),
          ),
        ],
      ],
    );
  }
}

/// Seek bar that alone rebuilds on position ticks, so the rest of the
/// player stays still.
class _LiveProgress extends ConsumerWidget {
  const _LiveProgress({required this.duration, required this.onSeek, this.color, this.trackColor, this.showTimes = true, this.loopA, this.loopB});
  final Duration duration;
  final ValueChanged<Duration> onSeek;
  final Color? color;
  final Color? trackColor;
  final bool showTimes;
  final Duration? loopA;
  final Duration? loopB;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = ref.watch(nowPositionProvider).value;
    return ProgressBar(
      position: pos?.$1 ?? Duration.zero,
      buffered: pos?.$2 ?? Duration.zero,
      duration: duration,
      onSeek: onSeek,
      color: color,
      trackColor: trackColor,
      showTimes: showTimes,
      loopA: loopA,
      loopB: loopB,
    );
  }
}
