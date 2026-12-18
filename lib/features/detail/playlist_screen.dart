import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/playlist_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../../engine/recommendations/playlist_suggestions.dart';
import '../common/m3u.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../common/toast.dart';
import '../common/track_row.dart';
import 'detail_common.dart';

/// Your own playlist: play, edit, reorder, remove with undo, and suggested
/// songs based on what is already in it (spec 03 §7.3).
class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({required this.id, super.key});
  final String id;

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen> {
  bool _reorder = false;

  @override
  Widget build(BuildContext context) {
    final rowAsync = ref.watch(playlistRowProvider(widget.id));
    final row = rowAsync.value;
    final entries = ref.watch(playlistItemsProvider(widget.id)).value;
    if (row == null || entries == null) {
      if (rowAsync.hasValue && row == null) {
        return const DetailLoading(error: 'This playlist was deleted.');
      }
      return const DetailLoading();
    }
    final s = ref.read(servicesProvider);
    final tracks = [for (final e in entries) e.track];
    final ctx = QueueContext(type: 'playlist', id: row.id, title: row.name);
    final covers = tracks.map((t) => t.artworkUrl).whereType<String>().toSet().take(4).toList();
    final w = MediaQuery.sizeOf(context).width;
    final artSize = collectionArtSize(w);

    Future<void> removeMany(List<int> idx) async {
      final items = [for (final i in idx) entries[i].item];
      for (final it in items) {
        await s.playlists.removeItem(it);
      }
      showToast(items.length == 1 ? 'Removed from ${row.name}' : 'Removed ${plural(items.length, 'song')}', onUndo: () => s.playlists.restoreItems(items));
    }

    Future<void> remove(int i) => removeMany([i]);

    Future<void> more() => showActionMenu(
      context,
      actions: [
        MenuAction('Edit details', YIcons.edit, () async {
          final name = await promptText(context, title: 'Playlist name', initial: row.name);
          if (name == null || name.trim().isEmpty || !context.mounted) return;
          final desc = await promptText(context, title: 'Description', initial: row.description, hint: 'Optional', maxLength: 300);
          await s.playlists.rename(row.id, name.trim(), description: desc?.trim().isEmpty ?? true ? null : desc!.trim());
        }),
        MenuAction(row.pinnedAt == null ? 'Pin' : 'Unpin', YIcons.pin, () => s.playlists.setPinned(row.id, row.pinnedAt == null)),
        MenuAction(_reorder ? 'Done reordering' : 'Reorder', YIcons.dragHandle, () => setState(() => _reorder = !_reorder)),
        MenuAction('Add to queue', YIcons.queue, () async => s.player.addToQueue(tracks)),
        MenuAction('Remove duplicates', YIcons.selectAll, () async {
          final gone = await s.playlists.removeDuplicates(row.id);
          showToast(gone.isEmpty ? 'No duplicates' : 'Removed ${plural(gone.length, 'duplicate')}', onUndo: gone.isEmpty ? null : () => s.playlists.restoreItems([for (final e in gone) e.item]));
        }),
        MenuAction('Duplicate playlist', YIcons.duplicate, () async {
          final id = await s.playlists.duplicate(row.id);
          if (context.mounted) context.openPlaylist(id);
        }),
        MenuAction('Export as M3U', YIcons.export, () async {
          final dl = ref.read(downloadMapProvider).value ?? const {};
          await exportM3u(
            row.name,
            tracks,
            files: {
              for (final e in dl.entries)
                if (e.value.state == 'done' && e.value.filePath != null) e.key: e.value.filePath!,
            },
          );
        }),
        MenuAction('Delete playlist', YIcons.delete, () async {
          final ok = await confirm(context, title: 'Delete "${row.name}"?', message: 'This removes it from all your devices.');
          if (!ok) return;
          await s.playlists.delete(row.id);
          if (context.mounted) context.pop();
        }, danger: true),
      ],
    );

    return DetailScaffold(
      title: row.name,
      actions: [
        if (_reorder) YButton(label: 'Done', kind: YButtonKind.tertiary, compact: true, onPressed: () => setState(() => _reorder = false)),
        YIconButton(icon: YIcons.more, label: 'More', onPressed: more),
      ],
      header: CollectionHeader(
        eyebrow: row.sourceRef != null ? 'Playlist · from YouTube' : 'Playlist',
        title: row.name,
        art: CoverCollage(urls: covers, size: artSize, radius: Radii.artLarge),
        artUrl: covers.firstOrNull,
        stats: collectionStats(tracks),
        description: row.description,
        actions: playActions(
          ref,
          ctx,
          tracks,
          extra: [
            DownloadAllButton(tracks: tracks),
            YIconButton(icon: YIcons.more, label: 'More', onPressed: more),
          ],
        ),
      ),
      slivers: [
        if (tracks.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.x4),
              child: EmptyState(
                icon: YIcons.addToPlaylist,
                title: 'This playlist is empty',
                message: 'Add songs from search, an album, or the song menu.',
                actionLabel: 'Find songs',
                onAction: () => context.go('/search'),
              ),
            ),
          )
        else if (_reorder)
          _ReorderList(entries: entries)
        else
          TrackListSliver(tracks: tracks, context: ctx, onRemove: remove, onRemoveMany: removeMany, addedAt: [for (final e in entries) e.item.addedAt]),
        if (!_reorder) _Suggested(playlistId: row.id, tracks: tracks),
      ],
    );
  }
}

class _ReorderList extends ConsumerWidget {
  const _ReorderList({required this.entries});
  final List<PlaylistEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(servicesProvider);
    final c = context.colors;
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: g - Space.s),
      sliver: SliverReorderableList(
        itemCount: entries.length,
        onReorder: (from, to) async {
          final list = [...entries];
          final moved = list.removeAt(from);
          final dest = to > from ? to - 1 : to;
          list.insert(dest, moved);
          await s.playlists.move(moved.item, afterPosition: dest > 0 ? list[dest - 1].item.position : null, beforePosition: dest < list.length - 1 ? list[dest + 1].item.position : null);
        },
        itemBuilder: (_, i) => Material(
          key: ValueKey(entries[i].item.id),
          color: c.bg,
          child: TrackRow(
            track: entries[i].track,
            onTap: () {},
            trailing: ReorderableDragStartListener(
              index: i,
              child: Padding(
                padding: const EdgeInsets.all(Space.s),
                child: Icon(YIcons.dragHandle, color: c.text2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to 10 songs that fit the playlist, with one-tap add. They come from
/// its newest songs, so a song you add changes them at once; Refresh moves
/// on to other songs in the playlist and hides what was shown.
class _Suggested extends ConsumerStatefulWidget {
  const _Suggested({required this.playlistId, required this.tracks});
  final String playlistId;
  final List<Track> tracks;

  @override
  ConsumerState<_Suggested> createState() => _SuggestedState();
}

class _SuggestedState extends ConsumerState<_Suggested> {
  int _round = 0;
  final _shown = <String>{};
  List<Track> _last = const [];

  @override
  void didUpdateWidget(_Suggested old) {
    super.didUpdateWidget(old);
    // A song was added: start again from the newest songs.
    if (widget.tracks.length != old.tracks.length) {
      _round = 0;
      _shown.clear();
    }
  }

  void _refresh() => setState(() {
    _shown.addAll(_last.map((t) => t.id));
    _round++;
  });

  @override
  Widget build(BuildContext context) {
    final seeds = suggestionSeeds(widget.tracks, round: _round);
    if (seeds.isEmpty) return const SliverToBoxAdapter();
    final related = {for (final v in seeds) v: ref.watch(relatedProvider(v)).value ?? const <Track>[]};
    var picks = rankPlaylistSuggestions(widget.tracks, related, exclude: _shown);
    // Everything nearby was shown already: start over rather than go empty.
    if (picks.isEmpty && _shown.isNotEmpty) picks = rankPlaylistSuggestions(widget.tracks, related);
    _last = picks;
    if (picks.isEmpty) return const SliverToBoxAdapter();
    final s = ref.read(servicesProvider);
    final c = context.colors;
    return SliverToBoxAdapter(
      child: Gutter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Suggested songs',
              trailing: YIconButton(icon: YIcons.refresh, label: 'Refresh suggestions', color: c.text2, onPressed: _refresh),
            ),
            for (final t in picks)
              TrackRow(
                track: t,
                onTap: () => s.player.playTrack(t),
                trailing: YIconButton(
                  icon: YIcons.add,
                  label: 'Add to playlist',
                  color: c.accentText,
                  onPressed: () async {
                    await s.playlists.addTracks(widget.playlistId, [t]);
                    showToast('Added ${t.title}');
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
