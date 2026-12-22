import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../common/art_glow.dart';
import '../common/menus.dart';
import '../common/toast.dart';
import '../common/track_row.dart';

/// Everything you've played, newest first, grouped by day.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  static String dayLabel(DateTime d, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat.EEEE().format(d);
    return DateFormat.yMMMd().format(d);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    ref.watch(settingsTickProvider);
    final paused = s.settings.get(Settings.pauseHistory);
    final async = ref.watch(historyProvider);
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    final now = DateTime.now();
    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'History',
      onRefresh: () async => ref.invalidate(historyProvider),
      actions: [
        Builder(
          builder: (bctx) => YIconButton(
            icon: YIcons.more,
            label: 'More',
            onPressed: () {
              final box = bctx.findRenderObject()! as RenderBox;
              showActionMenu(
                context,
                at: box.localToGlobal(box.size.bottomCenter(Offset.zero)),
                actions: [
                  MenuAction(paused ? 'Resume history' : 'Pause history', paused ? YIcons.play : YIcons.pause, () => s.settings.set(Settings.pauseHistory, !paused)),
                  MenuAction('Clear history', YIcons.delete, danger: true, () async {
                    if (await confirm(context, title: 'Clear history?', message: 'This also resets your insights and mixes on every synced device.', action: 'Clear')) {
                      await s.library.clearHistory();
                      ref.invalidate(historyProvider);
                      showToast('History cleared');
                    }
                  }),
                ],
              ).ignore();
            },
          ),
        ),
      ],
      slivers: [
        if (paused)
          SliverToBoxAdapter(
            child: Gutter(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
                decoration: BoxDecoration(color: c.text1.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    Icon(YIcons.pause, size: 18, color: c.text1),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Text(
                        'History is paused. New plays aren’t saved.',
                        style: TypeScale.subhead.copyWith(color: c.text1, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ...switch (async) {
          AsyncData(:final value) when value.isEmpty => [
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.history, title: 'No plays yet', message: 'Songs you play show up here.'),
            ),
          ],
          AsyncData(:final value) => [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: g - Space.s),
              sliver: SliverList.builder(
                itemCount: value.length,
                itemBuilder: (_, i) {
                  final (row, track) = value[i];
                  final at = DateTime.fromMillisecondsSinceEpoch(row.startedAt);
                  final header = i == 0 || dayLabel(DateTime.fromMillisecondsSinceEpoch(value[i - 1].$1.startedAt), now) != dayLabel(at, now);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (header)
                        Padding(
                          padding: EdgeInsets.fromLTRB(Space.s, i == 0 ? Space.s : Space.xl, Space.s, Space.xs),
                          child: Text(
                            dayLabel(at, now),
                            style: TypeScale.title2.copyWith(color: c.text1, fontWeight: FontWeight.w800),
                          ),
                        ),
                      if (track != null) TrackRow(track: track, subtitle: '${track.artistLine} · ${DateFormat.jm().format(at)}', onTap: () => s.player.playTrack(track)),
                    ],
                  );
                },
              ),
            ),
          ],
          AsyncError(:final error) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorState(message: userMessage(error), onRetry: () => ref.invalidate(historyProvider)),
            ),
          ],
          _ => [const SliverToBoxAdapter(child: Gutter(child: SkeletonRows()))],
        },
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
  }
}
