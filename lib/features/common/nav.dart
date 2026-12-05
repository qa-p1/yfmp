import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/models.dart';

const tabBranches = ['home', 'search', 'library', 'you'];

/// Detail pages are pushed inside the current tab's stack so each tab keeps
/// its own history (spec 03 §1).
extension NavX on BuildContext {
  GoRouter get _r => GoRouter.of(this);

  String get currentPath => _r.routerDelegate.currentConfiguration.uri.path;

  String get _branch {
    final seg = currentPath.split('/').where((s) => s.isNotEmpty).firstOrNull;
    return tabBranches.contains(seg) ? seg! : 'home';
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
}
