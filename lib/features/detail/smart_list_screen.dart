import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/tiles.dart';
import 'detail_common.dart';

/// Lists built from your own data: liked, downloaded, recent, most played,
/// files on this device (spec 03 §7.1).
enum SmartList {
  liked('Liked songs', YIcons.liked, 'Songs you like show up here.'),
  downloaded('Downloaded', YIcons.downloaded, 'Download songs to play them without internet.'),
  recent('Recently played', YIcons.history, 'Songs you play show up here.'),
  top('Most played', YIcons.insights, 'Play some music and your favourites show up here.'),
  local('On this device', YIcons.localFile, 'Add a folder in Settings › Library to see your own files.');

  const SmartList(this.title, this.icon, this.empty);
  final String title;
  final IconData icon;
  final String empty;
}

final FutureProvider<List<Track>> _topTracksProvider = FutureProvider.autoDispose<List<Track>>((ref) async {
  final s = ref.watch(servicesProvider);
  final counts = await s.library.playCounts();
  final ids = (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(100).map((e) => e.key).toList();
  return s.library.tracksByIds(ids);
});

class SmartListScreen extends ConsumerWidget {
  const SmartListScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = SmartList.values.asNameMap()[id] ?? SmartList.liked;
    final async = switch (kind) {
      SmartList.liked => ref.watch(likedTracksProvider),
      SmartList.downloaded => ref.watch(downloadedTracksProvider),
      SmartList.recent => ref.watch(recentTracksProvider),
      SmartList.top => ref.watch(_topTracksProvider),
      SmartList.local => ref.watch(localTracksProvider),
    };
    final tracks = async.value;
    if (tracks == null) return DetailLoading(error: async.error);
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final size = w >= Layout.expandedMin ? 280.0 : 240.0;
    final ctx = QueueContext(
      type: kind == SmartList.local
          ? 'local'
          : kind == SmartList.downloaded
          ? 'downloads'
          : kind.name,
      id: kind.name,
      title: kind.title,
    );
    return DetailScaffold(
      title: kind.title,
      header: CollectionHeader(
        eyebrow: 'Playlist · automatic',
        title: kind.title,
        art: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.artLarge),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.accent, Color.lerp(c.accent, c.bg, 0.7)!]),
          ),
          child: Icon(kind.icon, size: size * 0.36, color: c.onAccent),
        ),
        stats: collectionStats(tracks),
        actions: playActions(ref, ctx, tracks, extra: [if (kind != SmartList.downloaded && kind != SmartList.local) DownloadAllButton(tracks: tracks)]),
      ),
      slivers: [
        if (tracks.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.x4),
              child: EmptyState(icon: kind.icon, message: kind.empty),
            ),
          )
        else
          TrackListSliver(tracks: tracks, context: ctx),
      ],
    );
  }
}
