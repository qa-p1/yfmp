/// What a pasted or opened link points at (spec 03 §6.4, spec 05 deep links).
sealed class LinkTarget {
  const LinkTarget();
}

final class SongLink extends LinkTarget {
  const SongLink(this.videoId, {this.playlistId});
  final String videoId;
  final String? playlistId;
}

final class PlaylistLink extends LinkTarget {
  const PlaylistLink(this.playlistId);
  final String playlistId;
}

final class AlbumLink extends LinkTarget {
  const AlbumLink(this.browseId);
  final String browseId;
}

final class ArtistLink extends LinkTarget {
  const ArtistLink(this.channelId);
  final String channelId;
}

/// `yfmp://pair?...` or the text pair code; handled by the sync setup.
final class PairLink extends LinkTarget {
  const PairLink(this.raw);
  final String raw;
}

final _videoId = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// Parses YouTube / YouTube Music share links and `yfmp://` deep links.
/// Returns null for anything else (including plain search text).
LinkTarget? parseLink(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(' ')) return null;
  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (uri == null || uri.host.isEmpty) return null;

  if (uri.scheme == 'yfmp') {
    final seg = uri.pathSegments;
    final id = seg.isEmpty ? '' : Uri.decodeComponent(seg.first);
    return switch (uri.host) {
      'pair' => PairLink(text),
      'song' when _videoId.hasMatch(id) => SongLink(id),
      'album' when id.isNotEmpty => AlbumLink(id),
      'artist' when id.isNotEmpty => ArtistLink(id),
      'playlist' when id.isNotEmpty => PlaylistLink(id),
      _ => null,
    };
  }

  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^(www\.|m\.)'), '');
  if (host == 'youtu.be') {
    final id = uri.pathSegments.firstOrNull ?? '';
    return _videoId.hasMatch(id) ? SongLink(id, playlistId: uri.queryParameters['list']) : null;
  }
  if (host != 'youtube.com' && host != 'music.youtube.com') return null;

  final seg = uri.pathSegments;
  final first = seg.firstOrNull ?? '';
  final v = uri.queryParameters['v'];
  final list = uri.queryParameters['list'];
  if (first == 'watch' && v != null && _videoId.hasMatch(v)) return SongLink(v, playlistId: list);
  if ((first == 'shorts' || first == 'embed' || first == 'live') && seg.length > 1 && _videoId.hasMatch(seg[1])) return SongLink(seg[1]);
  if (first == 'playlist' && list != null && list.isNotEmpty) {
    // Album playlists (OLAK5uy_) open as playlists; YouTube resolves them.
    return PlaylistLink(list);
  }
  if (first == 'browse' && seg.length > 1) {
    final id = seg[1];
    if (id.startsWith('MPREb')) return AlbumLink(id);
    if (id.startsWith('VL')) return PlaylistLink(id.substring(2));
    if (id.startsWith('UC')) return ArtistLink(id);
  }
  if (first == 'channel' && seg.length > 1 && seg[1].startsWith('UC')) return ArtistLink(seg[1]);
  return null;
}
