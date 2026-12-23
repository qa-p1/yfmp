import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/insights/insights.dart';
import '../common/art_glow.dart';
import '../common/nav.dart';
import '../common/track_row.dart';

/// Insights (spec 03 §8.1): everything is computed on this device from
/// your history; nothing leaves it.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  InsightsPeriod _period = InsightsPeriod.month;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    final async = ref.watch(insightsProvider(_period));
    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'Insights',
      slivers: [
        SliverToBoxAdapter(
          child: ChipBar(
            labels: [for (final p in InsightsPeriod.values) p.label],
            selected: _period.index,
            onSelect: (i) => setState(() => _period = InsightsPeriod.values[i ?? _period.index]),
            padding: EdgeInsets.symmetric(horizontal: g),
          ),
        ),
        ...switch (async) {
          AsyncData(:final value) when value.totalMs == 0 => [
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.insights, title: 'No insights yet', message: 'Play some music and your insights show up here.'),
            ),
          ],
          AsyncData(:final value) => _body(context, value, c),
          AsyncError(:final error) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorState(message: userMessage(error), onRetry: () => ref.invalidate(insightsProvider(_period))),
            ),
          ],
          _ => [
            const SliverToBoxAdapter(
              child: Gutter(
                child: Padding(
                  padding: EdgeInsets.only(top: Space.xl),
                  child: SkeletonRows(count: 6),
                ),
              ),
            ),
          ],
        },
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
  }

  List<Widget> _body(BuildContext context, Insights i, YColors c) {
    final s = ref.read(servicesProvider);
    final minutes = i.totalMs ~/ 60000;
    final prev = i.previousMs == null ? null : i.previousMs! ~/ 60000;
    final delta = prev == null || prev == 0 ? null : ((minutes - prev) / prev * 100).round();
    final top = [for (final t in i.topTracks) t.track];
    Widget card(Widget child) => Container(
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(color: c.surface1, borderRadius: BorderRadius.circular(Radii.card)),
      child: child,
    );
    return [
      SliverToBoxAdapter(
        child: Gutter(
          child: Padding(
            padding: const EdgeInsets.only(top: Space.l),
            child: card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Listening time', style: TypeScale.footnote.copyWith(color: c.text2)),
                  const SizedBox(height: Space.xs),
                  Text(
                    formatLength(Duration(milliseconds: i.totalMs)),
                    style: TypeScale.display.copyWith(color: c.text1, fontSize: 44, letterSpacing: -1.2),
                  ),
                  const SizedBox(height: Space.xxs),
                  Text(
                    [if (delta != null) '${delta >= 0 ? '+' : ''}$delta% vs the previous ${_period.label.toLowerCase()}', if (i.streakDays > 1) '${i.streakDays}-day streak'].join(', '),
                    style: TypeScale.subhead.copyWith(color: c.text2),
                  ),
                  if (i.dailyMinutes.length > 1) ...[
                    const SizedBox(height: Space.l),
                    DayBars(days: i.dailyMinutes, color: c.accent, base: c.text1.withValues(alpha: 0.08)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      if (i.topTracks.isNotEmpty) ...[
        const SliverToBoxAdapter(
          child: Gutter(child: SectionHeader(title: 'Top songs')),
        ),
        SliverToBoxAdapter(
          child: Gutter(
            child: Column(
              children: [
                for (final (n, t) in i.topTracks.take(10).indexed)
                  TrackRow(
                    track: t.track,
                    inset: false,
                    index: n + 1,
                    subtitle: '${t.track.artistLine}, ${plural(t.plays, 'play')}',
                    onTap: () => s.player.playContext(
                      const QueueContext(type: 'mix', id: 'insights-top', title: 'Your top songs'),
                      top,
                      startIndex: n,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      if (i.topArtists.isNotEmpty) ...[
        const SliverToBoxAdapter(
          child: Gutter(child: SectionHeader(title: 'Top artists')),
        ),
        SliverToBoxAdapter(
          child: _NameRow(names: i.topArtists, circle: true, onTap: (n) => n.id == null ? null : context.openArtist(n.id!)),
        ),
      ],
      if (i.topAlbums.isNotEmpty) ...[
        const SliverToBoxAdapter(
          child: Gutter(child: SectionHeader(title: 'Top albums')),
        ),
        SliverToBoxAdapter(
          child: _NameRow(names: i.topAlbums, circle: false, onTap: (n) => n.id == null ? null : context.openAlbum(n.id!)),
        ),
      ],
      const SliverToBoxAdapter(
        child: Gutter(child: SectionHeader(title: 'When you listen')),
      ),
      SliverToBoxAdapter(
        child: Gutter(
          child: card(_Clock(grid: i.clock, color: c.accent, base: c.text1.withValues(alpha: 0.07), text: c.text2)),
        ),
      ),
      if (i.newTracks.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Gutter(child: SectionHeader(title: 'New to you, ${i.newTracks.length}')),
        ),
        SliverToBoxAdapter(
          child: Gutter(
            child: Column(
              children: [
                for (final (n, t) in i.newTracks.take(8).indexed)
                  TrackRow(
                    track: t,
                    inset: false,
                    onTap: () => s.player.playContext(
                      const QueueContext(type: 'mix', id: 'insights-new', title: 'New to you'),
                      i.newTracks,
                      startIndex: n,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      SliverToBoxAdapter(
        child: Gutter(
          child: Padding(
            padding: const EdgeInsets.only(top: Space.xl),
            child: Text('Insights are worked out on this device from your history. Pause history in Settings › Privacy.', style: TypeScale.footnote.copyWith(color: c.text3)),
          ),
        ),
      ),
    ];
  }
}

class _NameRow extends StatelessWidget {
  const _NameRow({required this.names, required this.circle, required this.onTap});
  final List<RankedName> names;
  final bool circle;
  final void Function(RankedName) onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return ShelfRow(
      height: 120 + 44,
      padding: EdgeInsets.symmetric(horizontal: g),
      itemCount: math.min(names.length, 10),
      itemBuilder: (_, i) => SizedBox(
        width: 120,
        child: InkWell(
          onTap: () => onTap(names[i]),
          borderRadius: BorderRadius.circular(Radii.art),
          child: Column(
            crossAxisAlignment: circle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              ArtworkImage(url: names[i].artworkUrl, size: 120, circle: circle, radius: Radii.art),
              const SizedBox(height: Space.xs),
              Text(
                names[i].name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.bodyStrong.copyWith(color: c.text1),
              ),
              Text(plural(names[i].plays, 'play'), style: TypeScale.footnote.copyWith(color: c.text2)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Minutes per day as rounded bars that rise in on first show. Touch or
/// hover a bar to read its day and minutes above the chart; at rest the
/// busiest day is named.
class DayBars extends StatefulWidget {
  const DayBars({required this.days, required this.color, required this.base, super.key});
  final List<(DateTime, int)> days;
  final Color color;
  final Color base;

  @override
  State<DayBars> createState() => _DayBarsState();
}

class _DayBarsState extends State<DayBars> {
  int? _picked;

  int _indexAt(double x, double width) => (x / width * widget.days.length).floor().clamp(0, widget.days.length - 1);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final days = widget.days;
    final values = [for (final d in days) d.$2];
    final peak = values.indexed.fold<(int, int)>((0, -1), (best, e) => e.$2 > best.$2 ? e : best).$1;
    final shown = _picked ?? peak;
    final (day, mins) = days[shown];
    final label = '${MaterialLocalizations.of(context).formatMediumDate(day)}, $mins min';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          days[peak].$2 == 0 && _picked == null ? 'Nothing played yet' : (_picked == null ? 'Most on $label' : label),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TypeScale.footnote.weight(600).copyWith(color: c.text2),
        ),
        const SizedBox(height: Space.s),
        SizedBox(
          height: 120,
          child: LayoutBuilder(
            builder: (context, box) {
              void pick(Offset p) {
                final i = _indexAt(p.dx, box.maxWidth);
                if (i != _picked) setState(() => _picked = i);
              }

              return MouseRegion(
                onHover: (e) => pick(e.localPosition),
                onExit: (_) => setState(() => _picked = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (e) => pick(e.localPosition),
                  onHorizontalDragUpdate: (e) => pick(e.localPosition),
                  onHorizontalDragEnd: (_) => setState(() => _picked = null),
                  child: Semantics(
                    label: 'Minutes listened per day. $label',
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: context.reduceMotion ? 1 : 0, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: YCurves.glide,
                      builder: (_, grow, _) => CustomPaint(
                        size: Size.infinite,
                        painter: DayBarsPainter(values: values, color: widget.color, base: widget.base, grow: grow, picked: _picked),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class DayBarsPainter extends CustomPainter {
  DayBarsPainter({required this.values, required this.color, required this.base, this.grow = 1, this.picked});
  final List<int> values;
  final Color color;
  final Color base;

  /// 0 to 1 while the bars rise in; later bars start a little after earlier ones.
  final double grow;
  final int? picked;

  /// The rectangle of bar [i] in a chart of [size], fully grown.
  static Rect barRect(List<int> values, int i, Size size) {
    final maxV = values.fold(1, math.max).toDouble();
    final slot = size.width / values.length;
    final w = math.max(2, slot - 2).toDouble().clamp(2.0, 18.0);
    final v = values[i];
    final h = v == 0 ? 3.0 : math.max(4, size.height * v / maxV).toDouble();
    final x = i * slot + (slot - w) / 2;
    return Rect.fromLTWH(x, size.height - h, w, h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final n = values.length;
    for (var i = 0; i < n; i++) {
      final full = barRect(values, i, size);
      final local = ((grow * 1.4) - 0.4 * i / n).clamp(0.0, 1.0);
      final h = values[i] == 0 ? full.height : full.height * local;
      if (h <= 0) continue;
      final r = Radius.circular(math.min(4, full.width / 2));
      final rect = Rect.fromLTWH(full.left, size.height - h, full.width, h);
      final dim = picked != null && picked != i;
      final paint = Paint()..color = values[i] == 0 ? base : (dim ? color.withValues(alpha: 0.45) : color);
      canvas.drawRRect(RRect.fromRectAndCorners(rect, topLeft: r, topRight: r), paint);
    }
  }

  @override
  bool shouldRepaint(DayBarsPainter old) => old.values != values || old.color != color || old.grow != grow || old.picked != picked;
}

/// 7 × 24 heat grid; darker cells mean more minutes.
class _Clock extends StatelessWidget {
  const _Clock({required this.grid, required this.color, required this.base, required this.text});
  final List<List<int>> grid;
  final Color color;
  final Color base;
  final Color text;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final maxV = grid.expand((r) => r).fold(1, math.max);
    return LayoutBuilder(
      builder: (_, box) {
        final cell = ((box.maxWidth - 20) / 24).clamp(6.0, 22.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var d = 0; d < 7; d++)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      child: Text(_days[d], style: TypeScale.micro.copyWith(color: text)),
                    ),
                    for (var h = 0; h < 24; h++)
                      Container(
                        width: cell - 2,
                        height: cell - 2,
                        margin: const EdgeInsets.only(right: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: grid.length > d && grid[d].length > h && grid[d][h] > 0 ? Color.lerp(base, color, 0.2 + 0.8 * grid[d][h] / maxV) : base,
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 20, top: Space.xs),
              child: Row(
                children: [
                  for (final h in const [0, 6, 12, 18])
                    SizedBox(
                      width: cell * 6,
                      child: Text('${h.toString().padLeft(2, '0')}:00', style: TypeScale.micro.copyWith(color: text)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
