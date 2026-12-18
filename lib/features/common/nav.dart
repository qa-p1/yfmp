import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/models.dart';

const tabBranches = ['home', 'search', 'library', 'you'];

/// Detail pages are pushed inside the current tab's stack so each tab keeps
/// its own history (spec 03 §1).
extension NavX on BuildContext {
  GoRouter get _r => GoRouter.of(this);

  /// The page on top. The config's uri leaves out pages pushed on top (it
  /// read the tab's path while the player was open), so read the last match.
  String get currentPath {
    final config = _r.routerDelegate.currentConfiguration;
    return config.lastOrNull?.matchedLocation ?? config.uri.path;
  }

  /// The tab under whatever is on top. The player sits over the shell, so
  /// its own path names no tab: a link pushed onto another tab's stack from
  /// there gave the navigator two pages with one key and a blank screen.
  String get _branch {
    String? tab(String location) {
      final seg = location.split('/').where((s) => s.isNotEmpty).firstOrNull;
      return tabBranches.contains(seg) ? seg : null;
    }

    String? walk(List<RouteMatchBase> ms) {
      for (final m in ms.reversed) {
        final found = switch (m) {
          ImperativeRouteMatch(:final matches) => walk(matches.matches),
          ShellRouteMatch(:final matches) => walk(matches) ?? tab(m.matchedLocation),
          _ => tab(m.matchedLocation),
        };
        if (found != null) return found;
      }
      return null;
    }

    return walk(_r.routerDelegate.currentConfiguration.matches) ?? 'home';
  }

  void _push(String rel) {
    if (currentPath.startsWith('/player')) _r.pop();
    _r.push('/$_branch/$rel');
  }

  void openAlbum(String id) => _push('album/${Uri.encodeComponent(id)}');
  void openArtist(String id) => _push('artist/${Uri.encodeComponent(id)}');
  void openPlaylist(String id) => _push('playlist/${Uri.encodeComponent(id)}');
  void openRemotePlaylist(String id) => _push('ytplaylist/${Uri.encodeComponent(id)}');
  void openMix(String id) => _push('mix/${Uri.encodeComponent(id)}');
  void openMood(MoodCategory m) => _r.push('/$_branch/mood', extra: m);
  void openSmart(String id) => _push('smart/$id');
  void openChart(String id) => _push('chart/$id');
  void openSettings([String? section]) => _r.go(section == null ? '/you/settings' : '/you/settings/$section');
  void openPlayer() {
    if (!currentPath.startsWith('/player')) _r.push('/player');
  }

  void openItem(MediaItem item) {
    switch (item) {
      case AlbumItem(:final album):
        openAlbum(album.id);
      case ArtistItem(:final artist):
        openArtist(artist.id);
      case PlaylistItem(:final playlist):
        openRemotePlaylist(playlist.id);
      case TrackItem(:final track):
        if (track.albumId != null) openAlbum(track.albumId!);
    }
  }

  void goTab(int i) => _r.go('/${tabBranches[i]}');

  void goPath(String path) => _r.go(path);

  /// Pops the page this context belongs to, but only while it's still on
  /// top: a player that finishes closing after a link already closed it
  /// must not pop the page that link opened.
  void popIfCurrent() {
    if (ModalRoute.of(this)?.isCurrent ?? false) _r.pop();
  }
}
