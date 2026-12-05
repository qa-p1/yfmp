import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/recommendations/mixes.dart';
import '../common/menus.dart';
import '../common/tiles.dart';
import '../common/toast.dart';
import 'detail_common.dart';

/// An on-device mix (spec 04 §12). Mixes rebuild daily; "Save as playlist"
/// keeps today's version.
class MixScreen extends ConsumerWidget {
  const MixScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(mixesProvider);
    final mixes = async.value;
    if (mixes == null) return DetailLoading(error: async.error, onRetry: () => ref.invalidate(mixesProvider));
    final mix = mixes.where((m) => m.id == id).firstOrNull;
    if (mix == null) return const DetailLoading(error: 'This mix was refreshed. Open Home to see today’s mixes.');
    return _MixBody(mix: mix);
  }
}

class _MixBody extends ConsumerWidget {
  const _MixBody({required this.mix});
  final Mix mix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(servicesProvider);
    final ctx = QueueContext(type: 'mix', id: mix.id, title: mix.title);
    final covers = mix.tracks.map((t) => t.artworkUrl).whereType<String>().toSet().take(4).toList();
    final w = MediaQuery.sizeOf(context).width;
    return DetailScaffold(
      title: mix.title,
      header: CollectionHeader(
        eyebrow: 'Mix · made for you',
        title: mix.title,
        art: CoverCollage(urls: covers, size: w >= Layout.expandedMin ? 280 : 240, radius: Radii.artLarge),
        artUrl: covers.firstOrNull,
        subtitle: mix.subtitle,
        stats: collectionStats(mix.tracks),
        actions: playActions(
          ref,
          ctx,
          mix.tracks,
          extra: [
            YIconButton(
              icon: YIcons.addToPlaylist,
              label: 'Save as playlist',
              onPressed: () async {
                final name = await promptText(context, title: 'Save mix as playlist', initial: mix.title);
                if (name == null || name.trim().isEmpty) return;
                final id = await s.playlists.create(name.trim(), description: mix.subtitle);
                await s.playlists.addTracks(id, mix.tracks);
                showToast('Saved as $name');
              },
            ),
            DownloadAllButton(tracks: mix.tracks),
          ],
        ),
      ),
      slivers: [TrackListSliver(tracks: mix.tracks, context: ctx)],
    );
  }
}
