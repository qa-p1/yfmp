// App-level media models shared by engine, data and UI. Pure Dart.
// JSON helpers keep caches (yt_cache) and sync payloads simple.

import 'package:collection/collection.dart';

typedef Json = Map<String, Object?>;

/// A credited artist (id may be null for plain-text credits).
class ArtistRef {
  const ArtistRef(this.name, [this.id]);
  final String name;
  final String? id;

  Json toJson() => {'name': name, if (id != null) 'id': id};
  static ArtistRef fromJson(Json j) => ArtistRef(j['name']! as String, j['id'] as String?);

  @override
  bool operator ==(Object other) => other is ArtistRef && other.name == name && other.id == id;
  @override
  int get hashCode => Object.hash(name, id);
}

enum TrackSource { yt, local }

/// A playable song. `id` is `yt:<videoId>` or `local:<…>` (spec 06 §1).
class Track {
  const Track({
    required this.id,
    required this.title,
    this.artists = const [],
    this.albumId,
    this.albumTitle,
    this.durationMs,
    this.artworkUrl,
    this.explicit = false,
    this.year,
    this.trackNo,
    this.discNo,
    this.localPath,
    this.loudnessDb,
  });

  final String id;
  final String title;
  final List<ArtistRef> artists;
  final String? albumId;
  final String? albumTitle;
  final int? durationMs;
  final String? artworkUrl;
  final bool explicit;
  final int? year;
  final int? trackNo;

  /// Disc number for multi-disc releases (local files carry it).
  final int? discNo;
  final String? localPath;
  final double? loudnessDb;

  TrackSource get source => id.startsWith('local:') ? TrackSource.local : TrackSource.yt;
  bool get isLocal => source == TrackSource.local;

  /// The YouTube video id, or null for local tracks.
  String? get videoId => id.startsWith('yt:') ? id.substring(3) : null;

  String get artistLine => artists.map((a) => a.name).join(', ');
  String? get primaryArtist => artists.firstOrNull?.name;

  Track copyWith({String? artworkUrl, int? durationMs, double? loudnessDb, String? albumId, String? albumTitle, String? localPath, List<ArtistRef>? artists}) => Track(
    id: id,
    title: title,
    artists: artists ?? this.artists,
    albumId: albumId ?? this.albumId,
    albumTitle: albumTitle ?? this.albumTitle,
    durationMs: durationMs ?? this.durationMs,
    artworkUrl: artworkUrl ?? this.artworkUrl,
    explicit: explicit,
    year: year,
    trackNo: trackNo,
    discNo: discNo,
    localPath: localPath ?? this.localPath,
    loudnessDb: loudnessDb ?? this.loudnessDb,
  );

  Json toJson() => {
    'id': id,
    'title': title,
    'artists': [for (final a in artists) a.toJson()],
    if (albumId != null) 'albumId': albumId,
    if (albumTitle != null) 'albumTitle': albumTitle,
    if (durationMs != null) 'durationMs': durationMs,
    if (artworkUrl != null) 'artworkUrl': artworkUrl,
    if (explicit) 'explicit': true,
    if (year != null) 'year': year,
    if (trackNo != null) 'trackNo': trackNo,
    if (discNo != null) 'discNo': discNo,
    if (localPath != null) 'localPath': localPath,
    if (loudnessDb != null) 'loudnessDb': loudnessDb,
  };

  static Track fromJson(Json j) => Track(
    id: j['id']! as String,
    title: j['title']! as String,
    artists: [for (final a in (j['artists'] as List<Object?>? ?? const [])) ArtistRef.fromJson((a! as Map).cast<String, Object?>())],
    albumId: j['albumId'] as String?,
    albumTitle: j['albumTitle'] as String?,
    durationMs: (j['durationMs'] as num?)?.toInt(),
    artworkUrl: j['artworkUrl'] as String?,
    explicit: j['explicit'] as bool? ?? false,
    year: (j['year'] as num?)?.toInt(),
    trackNo: (j['trackNo'] as num?)?.toInt(),
    discNo: (j['discNo'] as num?)?.toInt(),
    localPath: j['localPath'] as String?,
    loudnessDb: (j['loudnessDb'] as num?)?.toDouble(),
  );

  @override
  bool operator ==(Object other) => other is Track && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

enum AlbumKind {
  album('Album'),
  single('Single'),
  ep('EP');

  const AlbumKind(this.label);
  final String label;

  static AlbumKind parse(String? s) {
    final l = (s ?? '').toLowerCase();
    if (l.contains('single')) return AlbumKind.single;
    if (l == 'ep' || l.contains(' ep')) return AlbumKind.ep;
    return AlbumKind.album;
  }
}

/// Lightweight album reference used in shelves and search.
class AlbumRef {
  const AlbumRef({required this.id, required this.title, this.artists = const [], this.year, this.kind = AlbumKind.album, this.artworkUrl});

  final String id;
  final String title;
  final List<ArtistRef> artists;
  final int? year;
  final AlbumKind kind;
  final String? artworkUrl;

  String? get browseId => id.startsWith('yt:') ? id.substring(3) : null;
  String get artistLine => artists.map((a) => a.name).join(', ');

  Json toJson() => {
    'id': id,
    'title': title,
    'artists': [for (final a in artists) a.toJson()],
    if (year != null) 'year': year,
    'kind': kind.name,
    if (artworkUrl != null) 'artworkUrl': artworkUrl,
  };

  static AlbumRef fromJson(Json j) => AlbumRef(
    id: j['id']! as String,
    title: j['title']! as String,
    artists: [for (final a in (j['artists'] as List<Object?>? ?? const [])) ArtistRef.fromJson((a! as Map).cast<String, Object?>())],
    year: (j['year'] as num?)?.toInt(),
    kind: AlbumKind.values.byName(j['kind'] as String? ?? 'album'),
    artworkUrl: j['artworkUrl'] as String?,
  );
}

/// A full album with its tracks.
class Album {
  const Album({required this.ref, required this.tracks, this.description, this.playlistId});

  final AlbumRef ref;
  final List<Track> tracks;
  final String? description;

  /// The audio playlist id (OLAK5uy_…) used for "radio" and shuffle.
  final String? playlistId;

  int get totalMs => tracks.fold(0, (s, t) => s + (t.durationMs ?? 0));

  Json toJson() => {
    'ref': ref.toJson(),
    'tracks': [for (final t in tracks) t.toJson()],
    if (description != null) 'description': description,
    if (playlistId != null) 'playlistId': playlistId,
  };

  static Album fromJson(Json j) => Album(
    ref: AlbumRef.fromJson((j['ref']! as Map).cast()),
    tracks: [for (final t in j['tracks']! as List<Object?>) Track.fromJson((t! as Map).cast())],
    description: j['description'] as String?,
    playlistId: j['playlistId'] as String?,
  );
}

class ArtistSummary {
  const ArtistSummary({required this.id, required this.name, this.thumbnailUrl, this.subtitle});

  final String id;
  final String name;
  final String? thumbnailUrl;
  final String? subtitle;

  String? get channelId => id.startsWith('yt:') ? id.substring(3) : null;

  Json toJson() => {'id': id, 'name': name, if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl, if (subtitle != null) 'subtitle': subtitle};

  static ArtistSummary fromJson(Json j) => ArtistSummary(id: j['id']! as String, name: j['name']! as String, thumbnailUrl: j['thumbnailUrl'] as String?, subtitle: j['subtitle'] as String?);
}

class ArtistPage {
  const ArtistPage({
    required this.summary,
    this.topSongs = const [],
    this.albums = const [],
    this.singles = const [],
    this.related = const [],
    this.description,
    this.shuffleOrRadioPlaylistId,
    this.songsBrowseId,
  });

  final ArtistSummary summary;
  final List<Track> topSongs;
  final List<AlbumRef> albums;
  final List<AlbumRef> singles;
  final List<ArtistSummary> related;
  final String? description;
  final String? shuffleOrRadioPlaylistId;
  final String? songsBrowseId;

  Json toJson() => {
    'summary': summary.toJson(),
    'topSongs': [for (final t in topSongs) t.toJson()],
    'albums': [for (final a in albums) a.toJson()],
    'singles': [for (final a in singles) a.toJson()],
    'related': [for (final a in related) a.toJson()],
    if (description != null) 'description': description,
    if (shuffleOrRadioPlaylistId != null) 'radio': shuffleOrRadioPlaylistId,
    if (songsBrowseId != null) 'songsBrowseId': songsBrowseId,
  };

  static ArtistPage fromJson(Json j) => ArtistPage(
    summary: ArtistSummary.fromJson((j['summary']! as Map).cast()),
    topSongs: [for (final t in j['topSongs']! as List<Object?>) Track.fromJson((t! as Map).cast())],
    albums: [for (final t in j['albums']! as List<Object?>) AlbumRef.fromJson((t! as Map).cast())],
    singles: [for (final t in j['singles']! as List<Object?>) AlbumRef.fromJson((t! as Map).cast())],
    related: [for (final t in j['related']! as List<Object?>) ArtistSummary.fromJson((t! as Map).cast())],
    description: j['description'] as String?,
    shuffleOrRadioPlaylistId: j['radio'] as String?,
    songsBrowseId: j['songsBrowseId'] as String?,
  );
}

/// A YouTube Music playlist reference (community, featured, or mood).
class PlaylistRef {
  const PlaylistRef({required this.id, required this.title, this.subtitle, this.artworkUrl});

  /// `ytpl:<playlistId>` (without the VL prefix).
  final String id;
  final String title;
  final String? subtitle;
  final String? artworkUrl;

  String get playlistId => id.substring(5);

  Json toJson() => {'id': id, 'title': title, if (subtitle != null) 'subtitle': subtitle, if (artworkUrl != null) 'artworkUrl': artworkUrl};

  static PlaylistRef fromJson(Json j) => PlaylistRef(id: j['id']! as String, title: j['title']! as String, subtitle: j['subtitle'] as String?, artworkUrl: j['artworkUrl'] as String?);
}

class RemotePlaylist {
  const RemotePlaylist({required this.ref, required this.tracks, this.author, this.continuation});

  final PlaylistRef ref;
  final List<Track> tracks;
  final String? author;
  final String? continuation;
}

/// One item in a shelf: a track, album, artist or playlist.
sealed class MediaItem {
  const MediaItem();
  String get id;
  String get title;
  String? get subtitle;
  String? get artworkUrl;

  Json toJson();

  static MediaItem fromJson(Json j) => switch (j['t']) {
    'track' => TrackItem(Track.fromJson((j['v']! as Map).cast())),
    'album' => AlbumItem(AlbumRef.fromJson((j['v']! as Map).cast())),
    'artist' => ArtistItem(ArtistSummary.fromJson((j['v']! as Map).cast())),
    _ => PlaylistItem(PlaylistRef.fromJson((j['v']! as Map).cast())),
  };
}

final class TrackItem extends MediaItem {
  const TrackItem(this.track);
  final Track track;
  @override
  String get id => track.id;
  @override
  String get title => track.title;
  @override
  String? get subtitle => track.artistLine;
  @override
  String? get artworkUrl => track.artworkUrl;
  @override
  Json toJson() => {'t': 'track', 'v': track.toJson()};
}

final class AlbumItem extends MediaItem {
  const AlbumItem(this.album);
  final AlbumRef album;
  @override
  String get id => album.id;
  @override
  String get title => album.title;
  @override
  String? get subtitle => [album.kind.label, if (album.artistLine.isNotEmpty) album.artistLine, if (album.year != null) '${album.year}'].join(' · ');
  @override
  String? get artworkUrl => album.artworkUrl;
  @override
  Json toJson() => {'t': 'album', 'v': album.toJson()};
}

final class ArtistItem extends MediaItem {
  const ArtistItem(this.artist);
  final ArtistSummary artist;
  @override
  String get id => artist.id;
  @override
  String get title => artist.name;
  @override
  String? get subtitle => artist.subtitle;
  @override
  String? get artworkUrl => artist.thumbnailUrl;
  @override
  Json toJson() => {'t': 'artist', 'v': artist.toJson()};
}

final class PlaylistItem extends MediaItem {
  const PlaylistItem(this.playlist);
  final PlaylistRef playlist;
  @override
  String get id => playlist.id;
  @override
  String get title => playlist.title;
  @override
  String? get subtitle => playlist.subtitle;
  @override
  String? get artworkUrl => playlist.artworkUrl;
  @override
  Json toJson() => {'t': 'playlist', 'v': playlist.toJson()};
}

/// A titled row of items (Home shelves, artist sections, search sections).
class Shelf {
  const Shelf({required this.title, required this.items, this.key, this.browseId});

  final String title;
  final List<MediaItem> items;

  /// Stable key such as `quick-picks`, `global-trending`, `region-top`.
  final String? key;
  final String? browseId;

  Json toJson() => {
    'title': title,
    'items': [for (final i in items) i.toJson()],
    if (key != null) 'key': key,
    if (browseId != null) 'browseId': browseId,
  };

  static Shelf fromJson(Json j) =>
      Shelf(title: j['title']! as String, items: [for (final i in j['items']! as List<Object?>) MediaItem.fromJson((i! as Map).cast())], key: j['key'] as String?, browseId: j['browseId'] as String?);
}

class SearchResults {
  const SearchResults({this.top, this.songs = const [], this.albums = const [], this.artists = const [], this.playlists = const [], this.continuation});

  final MediaItem? top;
  final List<Track> songs;
  final List<AlbumRef> albums;
  final List<ArtistSummary> artists;
  final List<PlaylistRef> playlists;
  final String? continuation;

  bool get isEmpty => top == null && songs.isEmpty && albums.isEmpty && artists.isEmpty && playlists.isEmpty;
}

class MoodCategory {
  const MoodCategory({required this.title, required this.browseId, required this.params, this.colorArgb});

  final String title;
  final String browseId;
  final String params;
  final int? colorArgb;

  Json toJson() => {'title': title, 'browseId': browseId, 'params': params, if (colorArgb != null) 'color': colorArgb};

  static MoodCategory fromJson(Json j) => MoodCategory(title: j['title']! as String, browseId: j['browseId']! as String, params: j['params']! as String, colorArgb: (j['color'] as num?)?.toInt());
}

/// A resolved audio stream for one track.
class ResolvedStream {
  const ResolvedStream({
    required this.url,
    required this.client,
    required this.itag,
    required this.mimeType,
    required this.bitrate,
    required this.expiresAt,
    required this.userAgent,
    this.contentLength,
    this.loudnessDb,
    this.durationMs,
  });

  final String url;
  final String client;
  final int itag;
  final String mimeType;
  final int bitrate;
  final int? contentLength;
  final DateTime expiresAt;
  final String userAgent;
  final double? loudnessDb;
  final int? durationMs;

  String get extension => mimeType.contains('webm') ? 'webm' : 'm4a';
  String get codec => mimeType.contains('opus') ? 'opus' : 'aac';

  /// Spec 04 §6: a cached resolution is valid until 30 min before expiry.
  bool get isFresh => DateTime.now().isBefore(expiresAt.subtract(const Duration(minutes: 30)));

  /// Bumped when the resolver changes how URLs are chosen, so rows written
  /// by an older build (unprobed IOS URLs) are not reused.
  static const cacheVersion = 2;

  Json toJson() => {
    'v': cacheVersion,
    'url': url,
    'client': client,
    'itag': itag,
    'mime': mimeType,
    'bitrate': bitrate,
    if (contentLength != null) 'len': contentLength,
    'exp': expiresAt.millisecondsSinceEpoch,
    'ua': userAgent,
    if (loudnessDb != null) 'loud': loudnessDb,
    if (durationMs != null) 'dur': durationMs,
  };

  static ResolvedStream fromJson(Json j) => ResolvedStream(
    url: j['url']! as String,
    client: j['client']! as String,
    itag: (j['itag']! as num).toInt(),
    mimeType: j['mime']! as String,
    bitrate: (j['bitrate']! as num).toInt(),
    contentLength: (j['len'] as num?)?.toInt(),
    expiresAt: DateTime.fromMillisecondsSinceEpoch((j['exp']! as num).toInt()),
    userAgent: j['ua']! as String,
    loudnessDb: (j['loud'] as num?)?.toDouble(),
    durationMs: (j['dur'] as num?)?.toInt(),
  );
}

/// Lyrics for one track.
class Lyrics {
  const Lyrics({required this.provider, this.plain, this.lines = const [], this.userEdited = false});

  final String provider;
  final String? plain;
  final List<LyricLine> lines;
  final bool userEdited;

  bool get synced => lines.isNotEmpty;
}

class LyricLine {
  const LyricLine(this.startMs, this.text);
  final int startMs;
  final String text;

  @override
  bool operator ==(Object other) => other is LyricLine && other.startMs == startMs && other.text == text;
  @override
  int get hashCode => Object.hash(startMs, text);
  @override
  String toString() => '[$startMs] $text';
}
