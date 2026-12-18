import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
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
              child: EmptyState(icon: YIcons.insights, message: 'Play some music and your insights show up here.'),
            ),
          ],
          AsyncData(:final value) => _body(context, value, c),
          AsyncError(:final error) => [SliverFillRemaining(hasScrollBody: false, child: ErrorState(message: userMessage(error)))],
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
      padding: const EdgeInsets.all(Space.l),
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
                    style: TypeScale.display.copyWith(color: c.text1),
                  ),
                  Text(
                    [if (delta != null) '${delta >= 0 ? '+' : ''}$delta% vs the previous ${_period.label.toLowerCase()}', if (i.streakDays > 1) '${i.streakDays}-day streak'].join(' · '),
                    style: TypeScale.subhead.copyWith(color: c.text2),
                  ),
                  if (i.dailyMinutes.length > 1) ...[
                    const SizedBox(height: Space.l),
                    SizedBox(
                      height: 120,
                      child: _Bars(values: [for (final d in i.dailyMinutes) d.$2], color: c.accent, base: c.surface3),
                    ),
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
                    index: n + 1,
                    subtitle: '${t.track.artistLine} · ${plural(t.plays, 'play')}',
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
          child: card(_Clock(grid: i.clock, color: c.accent, base: c.surface2, text: c.text2)),
        ),
      ),
      if (i.newTracks.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Gutter(child: SectionHeader(title: 'New to you · ${i.newTracks.length}')),
        ),
        SliverToBoxAdapter(
          child: Gutter(
            child: Column(
              children: [
                for (final (n, t) in i.newTracks.take(8).indexed)
                  TrackRow(
                    track: t,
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

/// Minutes per day as rounded bars.
class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.color, required this.base});
  final List<int> values;
  final Color color;
  final Color base;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Minutes listened per day, most ${values.fold(0, math.max)}',
    child: CustomPaint(size: Size.infinite, painter: _BarsPainter(values, color, base)),
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.values, this.color, this.base);
  final List<int> values;
  final Color color;
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxV = values.fold(1, math.max).toDouble();
    final slot = size.width / values.length;
    final w = math.max(1.5, slot * 0.66);
    final r = Radius.circular(math.min(3, w / 2));
    for (final (i, v) in values.indexed) {
      final h = v == 0 ? 2.0 : math.max(3, size.height * v / maxV).toDouble();
      final x = i * slot + (slot - w) / 2;
      canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(x, size.height - h, w, h), topLeft: r, topRight: r), Paint()..color = v == 0 ? base : color);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.values != values || old.color != color;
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
                          borderRadius: BorderRadius.circular(2),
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
