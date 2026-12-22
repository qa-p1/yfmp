import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/youtube/regions.dart';
import '../common/art_glow.dart';
import '../common/track_row.dart';

/// Title of a chart card and page: worldwide, or your region by name.
String chartTitle(String id, String region) => id == 'global' ? 'Top songs worldwide' : 'Top songs in ${chartRegions[region] ?? region}';

/// A chart opened from Search: the ranked songs, Play to start from the top.
class ChartScreen extends ConsumerWidget {
  const ChartScreen({required this.id, super.key});

  /// `global` or `region`.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final async = ref.watch(homeProvider);
    final feed = async.value;
    final tracks = (id == 'global' ? feed?.global : feed?.regional) ?? const [];
    final title = chartTitle(id, s.region);
    final ctx = QueueContext(type: 'chart', id: 'chart:$id', title: title);
    return LargeTitlePage(
      background: const ArtGlow(),
      title: title,
      slivers: [
        if (tracks.isEmpty && async.isLoading && !async.hasError)
          const SliverToBoxAdapter(child: Gutter(child: SkeletonRows(count: 6)))
        else if (tracks.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(icon: YIcons.insights, title: 'No chart right now', message: 'Charts load with Home. Pull down on Home to try again.'),
          )
        else ...[
          SliverToBoxAdapter(
            child: Gutter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: Space.l),
                child: Row(
                  children: [
                    YButton(label: 'Play', icon: YIcons.play, onPressed: () => s.player.playContext(ctx, tracks)),
                    const SizedBox(width: Space.s),
                    YButton(label: 'Shuffle', icon: YIcons.shuffle, kind: YButtonKind.secondary, onPressed: () => s.player.playContext(ctx, tracks, shuffle: true)),
                  ],
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: tracks.length,
            itemBuilder: (_, i) => Gutter(
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${i + 1}',
                      style: TypeScale.headline.weight(600).copyWith(color: c.text2, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                  Expanded(
                    child: TrackRow(
                      track: tracks[i],
                      inset: false,
                      onTap: () => s.player.playContext(ctx, tracks, startIndex: i),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
