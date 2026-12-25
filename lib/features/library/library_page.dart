import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/rise_in.dart';
import '../../data/repositories/playlist_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/art_glow.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/sheets.dart';
import '../common/track_row.dart';
import '../detail/smart_list_screen.dart';
import '../home/home_page.dart' show playItem;

enum _View { all, playlists, songs, albums, artists, downloaded, local }

const _labels = ['Playlists', 'Songs', 'Albums', 'Artists', 'Downloaded', 'On this device'];

enum _Sort { recent, name, artist }

/// Library (spec 03 §7). Chips narrow the view; a second tap clears.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  _View _view = _View.all;
  bool _downloadedOnly = false;
  _Sort _sort = _Sort.recent;
  bool _grid = false;

  Future<void> _newPlaylist() async {
    final name = await promptText(context, title: 'New playlist', hint: 'Name');
    if (name == null || name.trim().isEmpty || !mounted) return;
    final id = await ref.read(servicesProvider).playlists.create(name.trim());
    if (mounted) context.openPlaylist(id);
  }

  @override
  Widget build(BuildContext context) {
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    final sortMenu = YIconButton(
      icon: YIcons.sort,
      label: 'Sort',
      onPressed: () async {
        final s = await pickOne(context, title: 'Sort by', value: _sort, options: const {_Sort.recent: 'Recently added', _Sort.name: 'Name', _Sort.artist: 'Artist'});
        if (s != null && mounted) setState(() => _sort = s);
      },
    );
    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'Library',
      actions: [
        sortMenu,
        YIconButton(icon: _grid ? YIcons.listView : YIcons.gridView, label: _grid ? 'List view' : 'Grid view', onPressed: () => setState(() => _grid = !_grid)),
        YIconButton(icon: YIcons.add, label: 'New playlist', onPressed: _newPlaylist),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.s),
            child: ChipBar(
              labels: _labels,
              selected: _view == _View.all ? null : _view.index - 1,
              onSelect: (i) => setState(() => _view = i == null ? _View.all : _View.values[i + 1]),
              padding: EdgeInsets.symmetric(horizontal: g),
            ),
          ),
        ),
        RiseScope(
          key: ValueKey((_view, _grid)),
          child: SliverMainAxisGroup(slivers: _body(context)),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
  }

  List<Widget> _body(BuildContext context) {
    final playlists = _sorted(ref.watch(playlistsProvider).value ?? const <PlaylistSummary>[], (p) => p.row.name, (p) => '', (p) => -p.row.createdAt);
    final albums = _sorted(ref.watch(savedAlbumsProvider).value ?? const <AlbumRef>[], (a) => a.title, (a) => a.artistLine, null);
    final artists = _sorted(ref.watch(followedArtistsProvider).value ?? const <ArtistSummary>[], (a) => a.name, (a) => a.name, null);
    final liked = ref.watch(likedTracksProvider).value ?? const <Track>[];
    final downloaded = ref.watch(downloadedTracksProvider).value ?? const <Track>[];
    final local = ref.watch(localTracksProvider).value ?? const <Track>[];

    switch (_view) {
      case _View.all:
        final pinned = playlists.where((p) => p.row.pinnedAt != null).toList();
        final rest = playlists.where((p) => p.row.pinnedAt == null).toList();
        final smart = <Widget>[
          _SmartRow(kind: SmartList.liked, count: liked.length),
          if (downloaded.isNotEmpty) _SmartRow(kind: SmartList.downloaded, count: downloaded.length),
          if (local.isNotEmpty) _SmartRow(kind: SmartList.local, count: local.length),
          for (final p in pinned) _PlaylistRow(p: p),
        ];
        final rows = <Widget>[
          if (_grid) ...smart,
          for (final p in rest) _PlaylistRow(p: p),
          for (final a in albums) _AlbumRow(a: a),
          for (final a in artists) _ArtistRow(a: a),
        ];
        if (playlists.isEmpty && albums.isEmpty && artists.isEmpty && liked.isEmpty && downloaded.isEmpty && local.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: YIcons.library,
                title: 'Your library is empty',
                message: 'Songs you like, albums you save and artists you follow live here.',
                actionLabel: 'New playlist',
                onAction: _newPlaylist,
              ),
            ),
          ];
        }
        return [
          if (_grid) _gridOf(rows) else ...[_quickOf(smart), _listOf(rows)],
        ];
      case _View.playlists:
        return [
          if (playlists.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.addToPlaylist, title: 'No playlists yet', message: 'Make one to keep songs together.', actionLabel: 'New playlist', onAction: _newPlaylist),
            )
          else
            _grid ? _gridOf([for (final p in playlists) _PlaylistRow(p: p)]) : _listOf([for (final p in playlists) _PlaylistRow(p: p)]),
        ];
      case _View.albums:
        final offline = {for (final t in downloaded) ?t.albumId};
        final shown = _downloadedOnly ? albums.where((a) => offline.contains(a.id)).toList() : albums;
        return [
          if (albums.isNotEmpty)
            SliverToBoxAdapter(
              child: Gutter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Space.s),
                  child: Wrap(
                    spacing: Space.s,
                    runSpacing: Space.s,
                    children: [
                      YButton(
                        label: 'Play a random album',
                        icon: YIcons.random,
                        kind: YButtonKind.secondary,
                        compact: true,
                        onPressed: shown.isEmpty ? null : () => playItem(ref, AlbumItem(shown[Random().nextInt(shown.length)])),
                      ),
                      YChip(label: 'Downloaded only', selected: _downloadedOnly, onTap: () => setState(() => _downloadedOnly = !_downloadedOnly)),
                    ],
                  ),
                ),
              ),
            ),
          if (albums.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.library, title: 'No saved albums', message: 'Albums you save show up here.'),
            )
          else if (shown.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.download, title: 'No downloaded albums', message: 'None of your saved albums are downloaded yet.'),
            )
          else
            _grid ? _gridOf([for (final a in shown) _AlbumRow(a: a)]) : _listOf([for (final a in shown) _AlbumRow(a: a)]),
        ];
      case _View.artists:
        return [
          if (artists.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.artist, title: 'No artists yet', message: 'Artists you follow show up here.'),
            )
          else
            _grid ? _gridOf([for (final a in artists) _ArtistRow(a: a)]) : _listOf([for (final a in artists) _ArtistRow(a: a)]),
        ];
      case _View.songs:
        // Everything you have: liked, downloaded and your own files, once each.
        final all = {
          for (final t in [...liked, ...downloaded, ...local]) t.id: t,
        }.values.toList();
        return _tracks(_sortTracks(all), 'library', 'Songs', 'Songs you like, download or add from this device show up here.');
      case _View.downloaded:
        return _tracks(_sortTracks(downloaded), 'downloads', 'Downloaded', SmartList.downloaded.empty);
      case _View.local:
        return [
          SliverToBoxAdapter(
            child: Gutter(
              child: Align(
                alignment: Alignment.centerLeft,
                child: YButton(label: 'Manage folders', icon: YIcons.folderAdd, kind: YButtonKind.tertiary, compact: true, onPressed: () => context.openSettings('library')),
              ),
            ),
          ),
          ..._tracks(_sortTracks(local), 'local', 'On this device', SmartList.local.empty),
        ];
    }
  }

  List<T> _sorted<T>(List<T> l, String Function(T) name, String Function(T) artist, int Function(T)? recent) {
    final out = [...l];
    switch (_sort) {
      case _Sort.name:
        out.sort((a, b) => name(a).toLowerCase().compareTo(name(b).toLowerCase()));
      case _Sort.artist:
        out.sort((a, b) => artist(a).toLowerCase().compareTo(artist(b).toLowerCase()));
      case _Sort.recent:
        if (recent != null) out.sort((a, b) => recent(a).compareTo(recent(b)));
    }
    return out;
  }

  List<Track> _sortTracks(List<Track> l) => _sorted(l, (t) => t.title, (t) => t.artistLine, null);

  List<Widget> _tracks(List<Track> tracks, String type, String title, String empty) {
    if (tracks.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(icon: YIcons.note, message: empty),
        ),
      ];
    }
    final s = ref.read(servicesProvider);
    final ctx = QueueContext(type: type, id: type, title: title);
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return [
      SliverToBoxAdapter(
        child: Gutter(
          child: Row(
            children: [
              Text(plural(tracks.length, 'song'), style: TypeScale.subhead.copyWith(color: context.colors.text2)),
              const Spacer(),
              YIconButton(icon: YIcons.shuffle, label: 'Shuffle', onPressed: () => s.player.playContext(ctx, tracks, shuffle: true)),
              YIconButton(icon: YIcons.playCircle, label: 'Play', onPressed: () => s.player.playContext(ctx, tracks)),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: g - Space.s),
        sliver: SliverList.builder(
          itemCount: tracks.length,
          itemBuilder: (_, i) => RiseIn(
            index: i,
            child: TrackRow(
              track: tracks[i],
              onTap: () => s.player.playContext(ctx, tracks, startIndex: i),
            ),
          ),
        ),
      ),
    ];
  }

  /// The lists you open most, as two columns of pills above everything else.
  Widget _quickOf(List<Widget> rows) {
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(g, Space.xs, g, Space.m),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: w >= Layout.expandedMin ? 4 : 2,
          mainAxisExtent: LibraryLook.quickArt,
          crossAxisSpacing: Space.s,
          mainAxisSpacing: Space.s,
        ),
        itemCount: rows.length,
        itemBuilder: (_, i) => RiseIn(
          index: i,
          child: _LibraryTileScope(quick: true, child: rows[i]),
        ),
      ),
    );
  }

  Widget _listOf(List<Widget> rows) {
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: g - Space.s),
      sliver: SliverList.list(
        children: [for (final (i, r) in rows.indexed) RiseIn(index: i + 2, child: r)],
      ),
    );
  }

  Widget _gridOf(List<Widget> rows) {
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    final tile = w >= Layout.expandedMin ? Layout.tileExpanded : Layout.tileCompact;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: g),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: tile + Space.l, mainAxisExtent: tile + 56, crossAxisSpacing: Space.m, mainAxisSpacing: Space.m),
        itemCount: rows.length,
        itemBuilder: (_, i) => RiseIn(
          index: i,
          child: _LibraryTileScope(grid: true, child: rows[i]),
        ),
      ),
    );
  }
}

/// Lets the same row widgets render as a list row or a grid tile.
class _LibraryTileScope extends InheritedWidget {
  const _LibraryTileScope({required super.child, this.grid = false, this.quick = false});
  final bool grid;
  final bool quick;

  static _LibraryTileScope? _of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<_LibraryTileScope>();
  static bool of(BuildContext c) => _of(c)?.grid ?? false;
  static bool quickOf(BuildContext c) => _of(c)?.quick ?? false;

  @override
  bool updateShouldNotify(_LibraryTileScope old) => old.grid != grid || old.quick != quick;
}

class _Entry extends StatelessWidget {
  const _Entry({required this.art, required this.title, required this.subtitle, required this.onTap, this.onMenu, this.trailing});
  final Widget Function(double size) art;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final void Function(Offset at)? onMenu;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (_LibraryTileScope.quickOf(context)) {
      return QuickTile(art: art(LibraryLook.quickArt), title: title, onTap: onTap, onLongPress: onMenu == null ? null : () => onMenu!(Offset.zero));
    }
    if (_LibraryTileScope.of(context)) {
      return LayoutBuilder(
        builder: (_, box) => InkWell(
          onTap: onTap,
          onSecondaryTapUp: onMenu == null ? null : (d) => onMenu!(d.globalPosition),
          onLongPress: onMenu == null ? null : () => onMenu!(Offset.zero),
          borderRadius: BorderRadius.circular(Radii.artLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              art(box.maxWidth),
              const SizedBox(height: Space.s),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.bodyStrong.weight(650).copyWith(color: c.text1),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.subhead.copyWith(color: c.text2),
              ),
            ],
          ),
        ),
      );
    }
    return GestureDetector(
      onSecondaryTapUp: onMenu == null ? null : (d) => onMenu!(d.globalPosition),
      child: InkWell(
        onTap: onTap,
        onLongPress: onMenu == null ? null : () => onMenu!(Offset.zero),
        borderRadius: BorderRadius.circular(Radii.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: 6),
          child: Row(
            children: [
              art(LibraryLook.rowArt),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.weight(650).copyWith(color: c.text1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.subhead.copyWith(color: c.text2),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: Space.s), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sizes for the library in the new look.
abstract final class LibraryLook {
  /// Art in a list row.
  static const double rowArt = 60;

  /// Art in a quick tile at the top of the library.
  static const double quickArt = 52;

  /// Corner radius for art: rounder as it grows.
  static double radius(double size) => size >= 120 ? 18 : (size >= 56 ? 12 : 8);
}

/// A pill at the top of the library for the lists you open most.
class QuickTile extends StatelessWidget {
  const QuickTile({required this.art, required this.title, required this.onTap, this.onLongPress, super.key});
  final Widget art;
  final String title;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface1,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Row(
          children: [
            art,
            const SizedBox(width: Space.m),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.subhead.weight(650).copyWith(color: c.text1, height: 1.2),
              ),
            ),
            const SizedBox(width: Space.s),
          ],
        ),
      ),
    );
  }
}

class _SmartRow extends StatelessWidget {
  const _SmartRow({required this.kind, required this.count});
  final SmartList kind;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _Entry(
      art: (size) => SmartArt(icon: kind.icon, size: size, color: c.accent),
      title: kind.title,
      subtitle: 'Playlist, ${plural(count, 'song')}',
      onTap: () => context.openSmart(kind.name),
      trailing: kind == SmartList.liked ? Icon(YIcons.pinned, size: 14, color: c.text2) : null,
    );
  }
}

class _PlaylistRow extends ConsumerWidget {
  const _PlaylistRow({required this.p});
  final PlaylistSummary p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    return _Entry(
      art: (size) => p.covers.isEmpty
          ? Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(LibraryLook.radius(size))),
              child: Icon(YIcons.note, color: c.text2, size: size * 0.4),
            )
          : CoverCollage(urls: p.covers, size: size, radius: LibraryLook.radius(size)),
      title: p.row.name,
      subtitle: 'Playlist, ${plural(p.count, 'song')}',
      onTap: () => context.openPlaylist(p.row.id),
      trailing: p.row.pinnedAt != null ? Icon(YIcons.pinned, size: 14, color: c.text2) : null,
      onMenu: (at) {
        final on = Lasting(context, ref);
        showActionMenu(
          context,
          at: at == Offset.zero ? null : at,
          actions: [
            MenuAction(p.row.pinnedAt == null ? 'Pin' : 'Unpin', YIcons.pin, () => s.playlists.setPinned(p.row.id, p.row.pinnedAt == null)),
            MenuAction('Play next', YIcons.queue, () async {
              final items = await s.playlists.watchItems(p.row.id).first;
              s.player.playNext([for (final e in items) e.track]);
            }),
            MenuAction('Delete playlist', YIcons.delete, () async {
              if (await confirm(on.page, title: 'Delete "${p.row.name}"?', message: 'This removes it from all your devices.')) {
                await s.playlists.delete(p.row.id);
              }
            }, danger: true),
          ],
        ).ignore();
      },
    );
  }
}

class _AlbumRow extends ConsumerWidget {
  const _AlbumRow({required this.a});
  final AlbumRef a;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Entry(
    art: (size) => ArtworkImage(url: a.artworkUrl, size: size, radius: LibraryLook.radius(size)),
    title: a.title,
    subtitle: '${a.kind.label}, ${a.artistLine}',
    onTap: () => context.openAlbum(a.id),
    onMenu: (at) => showAlbumMenu(context, ref, a, at: at == Offset.zero ? null : at),
  );
}

class _ArtistRow extends ConsumerWidget {
  const _ArtistRow({required this.a});
  final ArtistSummary a;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Entry(
    art: (size) => ArtworkImage(url: a.thumbnailUrl, size: size, circle: true),
    title: a.name,
    subtitle: 'Artist',
    onTap: () => context.openArtist(a.id),
    onMenu: (at) => showArtistMenu(context, ref, a, at: at == Offset.zero ? null : at),
  );
}
