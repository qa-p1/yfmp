import '../../models.dart';
import 'nav.dart';

enum RawKind { song, video, album, artist, playlist, episode, podcast, unknown }

/// An item parsed from any InnerTube renderer before conversion to app
/// models (port of ANM `YTItem`).
class RawItem {
  RawItem({
    required this.kind,
    required this.id,
    required this.title,
    this.thumbnail,
    this.explicit = false,
    this.artists = const [],
    this.albumId,
    this.albumTitle,
    this.durationMs,
    this.endpoint,
    this.subtitleTexts = const [],
    this.musicVideoType,
  });

  final RawKind kind;
  final String id;
  final String title;
  final String? thumbnail;
  final bool explicit;
  List<ArtistRef> artists;
  final String? albumId;
  final String? albumTitle;
  final int? durationMs;
  final J? endpoint;
  final List<String> subtitleTexts;
  final String? musicVideoType;

  bool get isPlayable => kind == RawKind.song || kind == RawKind.video;

  /// A music video rather than the studio track (YouTube marks those ATV).
  bool get isMusicVideo => kind == RawKind.video || (musicVideoType != null && musicVideoType != 'MUSIC_VIDEO_TYPE_ATV');

  int? get year {
    for (final t in subtitleTexts) {
      final m = RegExp(r'^(19|20)\d{2}$').firstMatch(t.trim());
      if (m != null) return int.parse(m.group(0)!);
    }
    return null;
  }

  Track toTrack({String? albumIdOverride, String? albumTitleOverride, String? artworkFallback, int? trackNo}) => Track(
    id: 'yt:$id',
    title: title,
    artists: artists,
    albumId: albumIdOverride ?? (albumId == null ? null : 'yt:$albumId'),
    albumTitle: albumTitleOverride ?? albumTitle,
    durationMs: durationMs,
    artworkUrl: thumbnail ?? artworkFallback,
    explicit: explicit,
    trackNo: trackNo,
  );

  AlbumRef toAlbumRef() => AlbumRef(id: 'yt:$id', title: title, artists: artists, year: year, kind: AlbumKind.parse(subtitleTexts.isEmpty ? null : subtitleTexts.first), artworkUrl: thumbnail);

  ArtistSummary toArtist() => ArtistSummary(id: 'yt:$id', name: title, thumbnailUrl: thumbnail, subtitle: subtitleTexts.where((t) => t.toLowerCase() != 'artist').join(' · ').ifEmpty());

  PlaylistRef toPlaylistRef() {
    var pid = id;
    if (pid.startsWith('VL')) pid = pid.substring(2);
    return PlaylistRef(id: 'ytpl:$pid', title: title, subtitle: subtitleTexts.join(' · ').ifEmpty(), artworkUrl: thumbnail);
  }

  MediaItem? toMediaItem() => switch (kind) {
    RawKind.song || RawKind.video => TrackItem(toTrack()),
    RawKind.album => AlbumItem(toAlbumRef()),
    RawKind.artist => ArtistItem(toArtist()),
    RawKind.playlist => PlaylistItem(toPlaylistRef()),
    _ => null,
  };
}

extension on String {
  String? ifEmpty() => isEmpty ? null : this;
}

const rendererKeys = ['musicResponsiveListItemRenderer', 'musicTwoRowItemRenderer', 'musicCardShelfRenderer'];

RawItem? itemFromRenderer(Object? value) {
  var r = asMap(value);
  if (r == null) return null;
  if (!rendererKeys.any(r.containsKey) && asMap(r['item']) != null) {
    r = asMap(r['item']);
  }
  if (r == null) return null;
  if (asMap(r['musicResponsiveListItemRenderer']) case final m?) return _responsive(m);
  if (asMap(r['musicTwoRowItemRenderer']) case final m?) return _twoRow(m);
  if (asMap(r['musicCardShelfRenderer']) case final m?) return _card(m);
  return null;
}

/// Items of a shelf renderer in order.
List<RawItem> itemsOfShelf(J shelf) {
  final contents = shelf['contents'] ?? shelf['items'] ?? const <Object?>[];
  return [
    for (final c in asList(contents)) ?itemFromRenderer(c),
  ];
}

String? _musicVideoType(J? endpoint) {
  if (endpoint == null) return null;
  final we = asMap(endpoint['watchEndpoint']) ?? endpoint;
  return dig(we, ['watchEndpointMusicSupportedConfigs', 'watchEndpointMusicConfig', 'musicVideoType']) as String?;
}

List<String> _texts(List<J> rs) => [
  for (final r in rs)
    if ((r['text'] as String? ?? '').trim() case final t when t.isNotEmpty && t != '•' && t != '·') t,
];

RawItem? _responsive(J r) {
  final columns = [
    for (final c in asList(r['flexColumns'])) runs(dig(c, ['musicResponsiveListItemFlexColumnRenderer', 'text'])),
  ].where((c) => c.isNotEmpty).toList();
  if (columns.isEmpty) return null;
  final title = columns.first.map((x) => x['text'] as String? ?? '').join().trim();
  if (title.isEmpty) return null;
  final endpoint = asMap(r['navigationEndpoint']) ?? _firstEndpoint(columns.first) ?? _overlayEndpoint(r) ?? findEndpoint(r);
  final subRuns = [for (final c in columns.skip(1)) ...c];
  final subTexts = _texts(subRuns);
  // Playlist items carry the id in playlistItemData when the title has no endpoint.
  final itemVideoId = dig(r, ['playlistItemData', 'videoId']) as String?;
  final vid = videoIdOf(endpoint) ?? itemVideoId;
  final kind = _kind(endpoint, title, subTexts, videoId: vid, pageType: pageTypeOf(r['navigationEndpoint']));
  final id = vid ?? browseIdOf(endpoint) ?? playlistIdOf(endpoint);
  if (id == null) return null;
  final artists = _artistsOrName(subRuns, subTexts, kind);
  final album = _albumRef(subRuns);
  final fixed = [
    for (final c in asList(r['fixedColumns'])) runsText(dig(c, ['musicResponsiveListItemFixedColumnRenderer', 'text'])),
  ];
  return RawItem(
    kind: kind,
    id: id,
    title: title,
    thumbnail: bestThumbnail(r['thumbnail']),
    explicit: hasExplicitBadge(r['badges']),
    artists: artists,
    albumId: album?.$1,
    albumTitle: album?.$2,
    durationMs: durationFromTexts([...subTexts, ...fixed]),
    endpoint: endpoint,
    subtitleTexts: subTexts,
    musicVideoType: _musicVideoType(endpoint),
  );
}

RawItem? _twoRow(J r) {
  final title = runsText(r['title']);
  if (title.isEmpty) return null;
  final subRuns = runs(r['subtitle']);
  final subTexts = _texts(subRuns);
  final endpoint = asMap(r['navigationEndpoint']) ?? _firstEndpoint(runs(r['title'])) ?? findEndpoint(r);
  final vid = videoIdOf(endpoint);
  final kind = _kind(endpoint, title, subTexts, videoId: vid, pageType: pageTypeOf(endpoint));
  final id = vid ?? browseIdOf(endpoint) ?? playlistIdOf(endpoint);
  if (id == null) return null;
  final album = _albumRef(subRuns);
  return RawItem(
    kind: kind,
    id: id,
    title: title,
    thumbnail: bestThumbnail(r['thumbnailRenderer']),
    explicit: hasExplicitBadge(r['subtitleBadges']),
    artists: _artistsOrName(subRuns, subTexts, kind),
    albumId: album?.$1,
    albumTitle: album?.$2,
    durationMs: durationFromTexts(subTexts),
    endpoint: endpoint,
    subtitleTexts: subTexts,
    musicVideoType: _musicVideoType(endpoint),
  );
}

RawItem? _card(J r) {
  final title = runsText(r['title']);
  if (title.isEmpty) return null;
  final subRuns = runs(r['subtitle']);
  final subTexts = _texts(subRuns);
  final endpoint = _firstEndpoint(runs(r['title'])) ?? asMap(r['onTap']) ?? findEndpoint(r['buttons']) ?? findEndpoint(r);
  final vid = videoIdOf(endpoint);
  final id = vid ?? browseIdOf(endpoint) ?? playlistIdOf(endpoint);
  if (id == null) return null;
  final album = _albumRef(subRuns);
  final kind = _kind(endpoint, title, subTexts, videoId: vid, pageType: pageTypeOf(endpoint));
  return RawItem(
    kind: kind,
    id: id,
    title: title,
    thumbnail: bestThumbnail(r['thumbnail']),
    explicit: hasExplicitBadge(r['subtitleBadges']),
    artists: _artistsOrName(subRuns, subTexts, kind),
    albumId: album?.$1,
    albumTitle: album?.$2,
    durationMs: durationFromTexts(subTexts),
    endpoint: endpoint,
    subtitleTexts: subTexts,
    musicVideoType: _musicVideoType(endpoint),
  );
}

bool _durationLike(String t) => RegExp(r'^\d{1,2}:\d{2}(:\d{2})?$').hasMatch(t.trim());

J? _firstEndpoint(List<J> rs) {
  for (final r in rs) {
    final e = asMap(r['navigationEndpoint']);
    if (e != null) return e;
  }
  return null;
}

J? _overlayEndpoint(J r) {
  final play = dig(r, ['overlay', 'musicItemThumbnailOverlayRenderer', 'content', 'musicPlayButtonRenderer', 'playNavigationEndpoint']);
  return asMap(play);
}

RawKind _kind(J? endpoint, String title, List<String> sub, {String? videoId, String? pageType}) {
  final text = sub.join(' ').toLowerCase();
  if (videoId != null) {
    if (text.contains('episode') || text.contains('podcast')) return RawKind.episode;
    final mvt = _musicVideoType(endpoint);
    return mvt == 'MUSIC_VIDEO_TYPE_OMV' || mvt == 'MUSIC_VIDEO_TYPE_UGC' ? RawKind.video : RawKind.song;
  }
  switch (pageType) {
    case 'MUSIC_PAGE_TYPE_ALBUM' || 'MUSIC_PAGE_TYPE_AUDIOBOOK':
      return RawKind.album;
    case 'MUSIC_PAGE_TYPE_ARTIST' || 'MUSIC_PAGE_TYPE_LIBRARY_ARTIST':
      return RawKind.artist;
    case 'MUSIC_PAGE_TYPE_PLAYLIST':
      return RawKind.playlist;
    case 'MUSIC_PAGE_TYPE_PODCAST_SHOW_DETAIL_PAGE':
      return RawKind.podcast;
  }
  final browseId = browseIdOf(endpoint) ?? '';
  final playlistId = playlistIdOf(endpoint) ?? '';
  if (browseId.startsWith('MPREb')) return RawKind.album;
  if (browseId.startsWith('UC') || text.startsWith('artist')) return RawKind.artist;
  if (text.contains('podcast')) return RawKind.podcast;
  if (playlistId.isNotEmpty || browseId.startsWith('VL') || text.contains('playlist')) {
    return RawKind.playlist;
  }
  return RawKind.unknown;
}

List<ArtistRef> _artistRefs(List<J> rs) {
  final out = <ArtistRef>[];
  for (final r in rs) {
    final text = (r['text'] as String? ?? '').trim();
    if (text.isEmpty || text == '•' || text == '·' || looksLikeMetric(text)) continue;
    final b = browseIdOf(asMap(r['navigationEndpoint']));
    if (b != null && (b.startsWith('UC') || b.startsWith('MPLA'))) {
      out.add(ArtistRef(text, 'yt:$b'));
    }
  }
  return out.take(4).toList();
}

/// Linked artists, or for a song or video whose artist has no link, the
/// first subtitle text that isn't a type word, count, year or length, so
/// the name shows instead of "Unknown artist".
List<ArtistRef> _artistsOrName(List<J> subRuns, List<String> subTexts, RawKind kind) {
  final linked = _artistRefs(subRuns);
  if (linked.isNotEmpty || (kind != RawKind.song && kind != RawKind.video)) return linked;
  final album = _albumRef(subRuns)?.$2;
  final name = subTexts.where((t) => !looksLikeMetric(t) && !_durationLike(t) && t != album).firstOrNull;
  return name == null ? linked : [ArtistRef(name)];
}

(String, String)? _albumRef(List<J> rs) {
  for (final r in rs) {
    final text = (r['text'] as String? ?? '').trim();
    final b = browseIdOf(asMap(r['navigationEndpoint']));
    if (text.isNotEmpty && b != null && b.startsWith('MPREb')) return (b, text);
  }
  return null;
}

/// Unique playable tracks in order.
List<RawItem> playableTracks(Iterable<RawItem> items) {
  final seen = <String>{};
  return [
    for (final i in items)
      if (i.isPlayable && seen.add(i.id)) i,
  ];
}

/// All shelves (carousel + list) with their titles, in document order.
Iterable<(String, J, String)> shelves(Object? raw) sync* {
  Iterable<(String, J, String)> visit(Object? v) sync* {
    if (v is Map) {
      for (final key in const ['musicCarouselShelfRenderer', 'musicShelfRenderer', 'musicPlaylistShelfRenderer']) {
        final r = asMap(v[key]);
        if (r != null) {
          final title = headerTitle(r['header']) ?? headerTitle(r['title']) ?? '';
          yield (title, r, key);
        }
      }
      for (final c in v.values) {
        yield* visit(c);
      }
    } else if (v is List) {
      for (final c in v) {
        yield* visit(c);
      }
    }
  }

  yield* visit(raw);
}
