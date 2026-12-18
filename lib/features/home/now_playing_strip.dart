import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../engine/models.dart';
import '../../engine/recommendations/radio_seed.dart';
import '../common/art_glow.dart';
import '../common/nav.dart';
import '../common/toast.dart';
import '../player/controls.dart';

/// A song's waveform shape: [count] bar heights in 0.22 to 1, the same for
/// the same [seed] every time. It is drawn from the song's id, not its
/// audio: a stable signature that looks like an audio envelope (smoothed,
/// with louder stretches), so each song has its own shape.
List<double> waveShape(String seed, int count) {
  if (count <= 0) return const [];
  var h = 0x811c9dc5;
  for (final u in seed.codeUnits) {
    h = ((h ^ u) * 0x01000193) & 0xffffffff;
  }
  final rnd = math.Random(h);
  final raw = [for (var i = 0; i < count; i++) rnd.nextDouble()];
  // A slow swell across the width, like verses and choruses.
  final phase = rnd.nextDouble() * math.pi * 2;
  final out = <double>[];
  for (var i = 0; i < count; i++) {
    final a = raw[(i - 1).clamp(0, count - 1)];
    final b = raw[i];
    final c = raw[(i + 1).clamp(0, count - 1)];
    final smooth = (a + 2 * b + c) / 4;
    final swell = 0.5 + 0.5 * math.sin(phase + i / count * math.pi * 3);
    out.add((0.22 + 0.78 * (0.55 * smooth + 0.45 * swell)).clamp(0.22, 1.0));
  }
  return out;
}

/// The strip for a page's bar: the song while one is loaded, else "Play
/// something you love" when there is something to start from (likes,
/// picked artists or history), else null so the page keeps its title.
Widget? nowPlayingStripFor(WidgetRef ref) {
  if (!ref.watch(nowPlayingProvider.select((n) => n.isEmpty))) return const NowPlayingStrip();
  final liked = ref.watch(likedIdsProvider).value?.isNotEmpty ?? false;
  final followed = ref.watch(followedIdsProvider).value?.isNotEmpty ?? false;
  final recent = ref.watch(recentTracksProvider).value?.isNotEmpty ?? false;
  return liked || followed || recent ? const NowPlayingStrip() : null;
}

/// Starts a radio from a song you love: a random liked song, else a top
/// song of an artist you picked, else something you played.
Future<void> playSomethingYouLove(WidgetRef ref) async {
  final s = ref.read(servicesProvider);
  final liked = await s.library.watchLiked().first;
  var artistTop = const <Track>[];
  if (liked.where((t) => t.videoId != null).isEmpty) {
    final seeds = (await s.library.tasteSeeds()).toList()..shuffle();
    for (final seed in seeds.take(2)) {
      try {
        final page = await s.yt.artist(seed.artistId.startsWith('yt:') ? seed.artistId.substring(3) : seed.artistId);
        artistTop = [...artistTop, ...page.topSongs];
      } on Object {
        // Offline or a failed page: fall through to history.
      }
    }
  }
  final recent = await s.library.watchRecentTracks().first;
  final seed = pickRadioSeed(liked: liked, artistTop: artistTop, recent: recent, avoid: _lastSeed);
  if (seed == null) {
    showToast('Like a few songs and this plays them');
    return;
  }
  _lastSeed = seed.id;
  await s.player.startRadio(seed);
}

String? _lastSeed;

/// A page's bar once its title scrolls away: the cover, the song and its
/// waveform in the cover's colours, filled up to where the song is; tap to
/// open the player. With nothing loaded it offers "Play something you
/// love", which starts a radio from your likes.
class NowPlayingStrip extends ConsumerWidget {
  const NowPlayingStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final np = ref.watch(nowPlayingProvider);
    final c = context.colors;
    final glow = ref.watch(glowColorsProvider) ?? [c.accent, Color.lerp(c.accent, const Color(0xFF6C4BFF), 0.6)!];
    final width = MediaQuery.sizeOf(context).width;
    if (np.isEmpty) {
      return Semantics(
        button: true,
        label: 'Play something you love',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => playSomethingYouLove(ref),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: c.text1, shape: BoxShape.circle),
                child: SizedBox.square(
                  dimension: 30,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Icon(YIcons.play, size: 15, color: c.bg),
                  ),
                ),
              ),
              const SizedBox(width: Space.m),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width * 0.5),
                child: Text(
                  'Play something you love',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.headline.copyWith(color: c.text1, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: Space.m),
              Expanded(
                child: SongWave(seed: 'yfmp', playing: false, progress: 0, colors: glow, rest: c.text1),
              ),
            ],
          ),
        ),
      );
    }
    final pos = ref.watch(nowPositionProvider).value?.$1 ?? Duration.zero;
    final dur = np.duration.inMilliseconds;
    final progress = dur <= 0 ? 0.0 : (pos.inMilliseconds / dur).clamp(0.0, 1.0);
    final left = dur <= 0 ? null : np.duration - pos;
    // Led by the waveform, not a second mini player: no cover and no
    // buttons, the name in the cover's colour, the time left at the end.
    final tint = Color.lerp(glow.first, c.text1, 0.35)!;
    return Semantics(
      button: true,
      label: 'Now playing, ${np.title}. Open the player',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: context.openPlayer,
        child: Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width * 0.38),
              child: Text(
                np.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.headline.copyWith(color: tint, fontWeight: FontWeight.w800, letterSpacing: -0.2),
              ),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: SongWave(seed: np.trackId ?? np.title, playing: np.playing && !np.buffering, progress: progress, colors: glow, rest: c.text1),
            ),
            if (left != null) ...[
              const SizedBox(width: Space.s),
              Text(
                '-${formatClock(left)}',
                style: TypeScale.footnote.copyWith(color: c.text2, fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The animated waveform. Bars sway gently while [playing] and ease down to
/// rest when paused, rather than freezing mid-motion; with Reduce Motion
/// they stand still. The part already played is painted in [colors], the
/// rest in a faint [rest]. The ticker runs only while playing on a visible
/// screen, so a paused song costs nothing.
class SongWave extends StatefulWidget {
  const SongWave({required this.seed, required this.playing, required this.progress, required this.colors, required this.rest, this.height = 30, super.key});
  final String seed;
  final bool playing;
  final double progress;
  final List<Color> colors;
  final Color rest;
  final double height;

  @override
  State<SongWave> createState() => _SongWaveState();
}

class _SongWaveState extends State<SongWave> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(0);
  double _energy = 0;
  Duration _last = Duration.zero;

  bool get _moving => widget.playing && !_reduce;
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = context.reduceMotion;
    _sync();
  }

  @override
  void didUpdateWidget(SongWave old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (_reduce) {
      _energy = 0;
      if (_ticker.isActive) _ticker.stop();
      return;
    }
    // Paused: keep ticking until the bars have settled, then stop.
    if ((_moving || _energy > 0.001) && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero ? 0.016 : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final target = _moving ? 1.0 : 0.0;
    // Ease towards playing or resting over about a third of a second.
    _energy += (target - _energy) * (1 - math.exp(-dt * 7));
    if (!_moving && _energy < 0.001) {
      _energy = 0;
      _ticker.stop();
    }
    _time.value += dt;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _WavePainter(
            seed: widget.seed,
            time: _time,
            energy: () => _energy,
            progress: widget.progress,
            colors: widget.colors,
            rest: widget.rest,
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.seed, required this.time, required this.energy, required this.progress, required this.colors, required this.rest}) : super(repaint: time);
  final String seed;
  final ValueNotifier<double> time;
  final double Function() energy;
  final double progress;
  final List<Color> colors;
  final Color rest;

  static const _bar = 3.5;
  static const _gap = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final n = ((size.width + _gap) / (_bar + _gap)).floor();
    if (n <= 0) return;
    final shape = waveShape(seed, n);
    final t = time.value;
    final e = energy();
    final played = Paint()..shader = LinearGradient(colors: colors.length > 1 ? colors : [colors.first, colors.first]).createShader(Offset.zero & size);
    final faint = Paint()..color = rest.withValues(alpha: 0.16);
    final mid = size.height / 2;
    for (var i = 0; i < n; i++) {
      // At rest each bar sits at 60% of its shape; playing, it sways
      // between about 45% and 100% with a travelling ripple.
      final sway = 0.5 + 0.5 * math.sin(t * 5.2 + i * 0.55) * math.cos(t * 1.7 - i * 0.21);
      final k = 0.6 + e * (sway * 0.55 - 0.15);
      final h = math.max(_bar, shape[i] * k * size.height);
      final x = i * (_bar + _gap);
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, mid - h / 2, _bar, h), const Radius.circular(_bar / 2));
      canvas.drawRRect(r, (i + 0.5) / n <= progress ? played : faint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.seed != seed || old.progress != progress || old.colors != colors || old.rest != rest;
}
