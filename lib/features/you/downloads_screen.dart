import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/src/providers/future_provider.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/basics.dart';
import '../../data/db/database.dart' show DownloadRow;
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/art_glow.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/track_row.dart';

/// Downloads (spec 03 §8.2): queue with progress, downloaded songs, failures
/// with a retry and a reason.
class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  int _tab = 1;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final rows = ref.watch(downloadsProvider).value ?? const <DownloadRow>[];
    final queue = rows.where((d) => const {'queued', 'running', 'paused'}.contains(d.state)).toList();
    final done = rows.where((d) => d.state == 'done').toList();
    final failed = rows.where((d) => d.state == 'failed').toList();
    final list = [queue, done, failed][_tab];
    final tracks = ref.watch(_tracksProvider(list.map((d) => d.trackId).join(','))).value ?? const <String, Track>{};
    final bytes = done.fold<int>(0, (a, d) => a + (d.bytesTotal ?? d.bytesDone));
    final paused = queue.isNotEmpty && queue.every((d) => d.state == 'paused');
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);

    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'Downloads',
      actions: [
        if (_tab == 0 && queue.isNotEmpty)
          YIconButton(icon: paused ? YIcons.play : YIcons.pause, label: paused ? 'Resume all' : 'Pause all', onPressed: paused ? s.downloads.resumeAll : s.downloads.pauseAll),
        YIconButton(icon: YIcons.settings, label: 'Download settings', onPressed: () => context.openSettings('downloads')),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Gutter(
            child: SegmentedTabs(
              labels: ['Queue${queue.isEmpty ? '' : ' · ${queue.length}'}', 'Downloaded', 'Failed${failed.isEmpty ? '' : ' · ${failed.length}'}'],
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
        ),
        if (_tab == 1 && done.isNotEmpty)
          SliverToBoxAdapter(
            child: Gutter(
              child: Padding(
                padding: const EdgeInsets.only(top: Space.m),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${plural(done.length, 'song')} · ${formatBytes(bytes)}', style: TypeScale.subhead.copyWith(color: c.text2)),
                    ),
                    YIconButton(
                      icon: YIcons.shuffle,
                      label: 'Shuffle downloads',
                      onPressed: () {
                        final all = [for (final d in done) ?tracks[d.trackId]];
                        s.player.playContext(const QueueContext(type: 'downloads', id: 'downloads', title: 'Downloaded'), all, shuffle: true);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_tab == 2 && failed.isNotEmpty)
          SliverToBoxAdapter(
            child: Gutter(
              child: Align(
                alignment: Alignment.centerLeft,
                child: YButton(
                  label: 'Retry all',
                  icon: YIcons.refresh,
                  kind: YButtonKind.tertiary,
                  compact: true,
                  onPressed: () async {
                    for (final d in failed) {
                      await s.downloads.retry(d.trackId);
                    }
                  },
                ),
              ),
            ),
          ),
        if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: [YIcons.download, YIcons.downloaded, YIcons.checkCircle][_tab],
              title: ['Nothing downloading', 'No downloads yet', 'All clear'][_tab],
              message: ['Songs you download wait here while they save.', 'Download songs to play them without internet.', 'Every download finished.'][_tab],
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(g - Space.s, Space.s, g - Space.s, 0),
            sliver: SliverList.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final d = list[i];
                final t = tracks[d.trackId];
                if (t == null) return const SizedBox(height: 60);
                return switch (_tab) {
                  0 => TrackRow(
                    track: t,
                    onTap: () {},
                    subtitle: switch (d.state) {
                      'paused' when d.retries > 0 => 'Retrying shortly',
                      'paused' => 'Paused',
                      'queued' => 'Waiting',
                      _ => 'Downloading · ${(d.progress * 100).round()}%${d.bytesTotal == null ? '' : ' of ${formatBytes(d.bytesTotal!)}'}',
                    },
                    trailing: DownloadRing(progress: d.state == 'running' ? d.progress : null, onCancel: () => s.downloads.remove(d.trackId)),
                  ),
                  1 => TrackRow(
                    track: t,
                    onTap: () {
                      final all = [for (final x in list) ?tracks[x.trackId]];
                      s.player.playContext(
                        const QueueContext(type: 'downloads', id: 'downloads', title: 'Downloaded'),
                        all,
                        startIndex: all.indexOf(t),
                      );
                    },
                    trailing: YIconButton(
                      icon: YIcons.delete,
                      label: 'Remove download',
                      color: c.text2,
                      onPressed: () async {
                        if (await confirm(context, title: 'Remove download?', message: '“${t.title}” will need internet to play.', action: 'Remove')) {
                          await s.downloads.remove(t.id);
                        }
                      },
                    ),
                  ),
                  _ => TrackRow(
                    track: t,
                    onTap: () {},
                    subtitle: failureMessageFor(d.errorCode ?? 'download.failed'),
                    trailing: YIconButton(icon: YIcons.refresh, label: 'Retry', color: c.accentText, onPressed: () => s.downloads.retry(t.id)),
                  ),
                };
              },
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
  }
}

final FutureProviderFamily<Map<String, Track>, String> _tracksProvider = FutureProvider.autoDispose.family<Map<String, Track>, String>((ref, ids) async {
  if (ids.isEmpty) return const {};
  final list = await ref.watch(servicesProvider).library.tracksByIds(ids.split(','));
  return {for (final t in list) t.id: t};
});

/// A song's download progress as a thin ring that fills smoothly, with the
/// cancel cross inside it. An empty ring means it is waiting its turn.
class DownloadRing extends StatelessWidget {
  const DownloadRing({required this.progress, required this.onCancel, super.key});

  /// 0 to 1 while downloading; null while queued or paused.
  final double? progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: progress == null ? 'Waiting' : '${(progress! * 100).round()} percent',
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: progress ?? 0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  value: v,
                  strokeWidth: 2.5,
                  strokeCap: StrokeCap.round,
                  color: c.text1,
                  backgroundColor: c.text1.withValues(alpha: 0.14),
                ),
              ),
            ),
            YIconButton(icon: YIcons.close, label: 'Cancel', size: 14, color: c.text1, onPressed: onCancel),
          ],
        ),
      ),
    );
  }
}
