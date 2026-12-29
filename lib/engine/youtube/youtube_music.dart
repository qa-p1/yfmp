import 'dart:async';

import '../../core/errors/app_failure.dart';
import '../../core/logging/log.dart';
import '../../core/utils/lru.dart';
import '../models.dart';
import 'parsing/items.dart';
import 'parsing/nav.dart';
import 'regions.dart';
import 'transport.dart';

/// Search filters (from ANM `SEARCH_FILTERS`).
enum SearchFilter {
  all(null),
  songs('EgWKAQIIAWoKEAkQBRAKEAMQBA%3D%3D'),
  videos('EgWKAQIQAWoKEAkQChAFEAMQBA%3D%3D'),
  albums('EgWKAQIYAWoKEAkQChAFEAMQBA%3D%3D'),
  artists('EgWKAQIgAWoKEAkQChAFEAMQBA%3D%3D'),
  playlists('EgeKAQQoADgBagwQDhAKEAMQBRAJEAQ%3D'),
  communityPlaylists('EgeKAQQoAEABagoQAxAEEAoQCRAF');

  const SearchFilter(this.params);
  final String? params;

  String? get decodedParams => params == null ? null : Uri.decodeComponent(params!);
}

class ChartResult {
  const ChartResult({required this.title, required this.tracks, this.topArtists = const []});
  final String title;
  final List<Track> tracks;
  final List<ArtistSummary> topArtists;
}

/// Facade over InnerTube (port of ANM `service.py`). All methods throw
/// [AppFailure]; parsers skip unknown items instead of failing.
class YouTubeMusic {
  YouTubeMusic(this.it);

  final InnerTube it;

  final _albumCache = LruCache<String, Album>(64, const Duration(hours: 6));
  final _artistCache = LruCache<String, ArtistPage>(32, const Duration(hours: 6));
  final _searchCache = LruCache<String, SearchResults>(32, const Duration(minutes: 10));
  final _relatedCache = LruCache<String, List<Track>>(64, const Duration(hours: 1));

  Future<T> _guard<T>(String what, Future<T> Function() body) async {
    try {
      return await body();
    } on AppFailure {
      rethrow;
    } on Object catch (e, st) {
      Log.e('yt', '$what parse failed', e, st);
      throw YoutubeChangedFailure('$what: $e');
    }
  }

  // ---------------------------------------------------------------- Home

  /// Home shelves from `FEmusic_home` plus one continuation page.
  Future<List<Shelf>> home() => _guard('home', () async {
    final raw = await it.browse(browseId: 'FEmusic_home');
    final out = _shelvesFrom(raw);
    final cont = findContinuation(dig(raw, ['contents', 'singleColumnBrowseResultsRenderer']));
    if (cont != null) {
      try {
        final more = await it.browse(continuation: cont);
        out.addAll(_shelvesFrom(more));
      } on AppFailure catch (e) {
        Log.w('yt', 'home continuation failed', e);
      }
    }
    final seen = <String>{};
    return [
      for (final s in out)
        if (seen.add(s.title.toLowerCase())) s,
    ];
  });

  List<Shelf> _shelvesFrom(Object? raw) => [
    for (final (title, shelf, _) in shelves(raw))
      if (title.isNotEmpty)
        if ([for (final i in itemsOfShelf(shelf)) ?i.toMediaItem()] case final items when items.isNotEmpty) Shelf(title: title, items: items, key: _homeKey(title)),
  ];

  static String? _homeKey(String title) {
    final t = normalizedTitle(title);
    if (t.contains('quick picks')) return 'quick-picks';
    if (t.contains('listen again')) return 'listen-again';
    if (t.contains('mixed for you') || t.contains('your mixes')) return 'mixes';
    return null;
  }

  // -------------------------------------------------------------- Charts

  /// Trending tracks for a chart country (`ZZ` = global), via the chart's
  /// video playlist (ANM `_chart_sync`).
  Future<ChartResult> chart(String country) => _guard('chart', () async {
    final raw = await it.browse(
      browseId: 'FEmusic_charts',
      formData: {
        'selectedValues': [country],
      },
    );
    final name = country == 'ZZ' ? 'global' : (chartRegions[country] ?? '').toLowerCase();
    final prefs = <List<String>>[
      ['trending 20', name],
      ['daily top music videos', name],
      ['top 100 music videos', name],
      ['trending'],
      ['daily top'],
      ['top 100'],
    ];
    RawItem? chosen;
    final topArtists = <ArtistSummary>[];
    final candidates = <RawItem>[];
    for (final (title, shelf, _) in shelves(raw)) {
      final t = normalizedTitle(title);
      final items = itemsOfShelf(shelf);
      if (t.contains('video charts') || t.contains('trending') || t.contains('top songs')) {
        candidates.addAll(items.where((i) => i.kind == RawKind.playlist));
      }
      if (t.startsWith('top artists')) {
        topArtists.addAll(items.where((i) => i.kind == RawKind.artist).map((i) => i.toArtist()));
      }
    }
    for (final p in prefs) {
      chosen = candidates.where((c) => p.every(normalizedTitle(c.title).contains)).firstOrNull;
      if (chosen != null) break;
    }
    chosen ??= candidates.firstOrNull;
    if (chosen == null) throw const YoutubeChangedFailure('no chart playlist');
    var pid = chosen.id;
    if (!pid.startsWith('VL')) pid = 'VL$pid';
    final pl = await it.browse(browseId: pid);
    final tracks = [for (final i in playableTracks(_allItems(pl)).take(20)) i.toTrack()];
    return ChartResult(title: chosen.title, tracks: tracks, topArtists: topArtists);
  });

  /// New albums & singles from Explore (falls back to an empty list).
  Future<List<AlbumRef>> newReleases() => _guard('explore', () async {
    final raw = await it.browse(browseId: 'FEmusic_explore');
    for (final (title, shelf, _) in shelves(raw)) {
      final t = normalizedTitle(title);
      if (t.contains('new albums') || t.contains('albums and singles') || t.contains('new releases')) {
        return [
          for (final i in itemsOfShelf(shelf))
            if (i.kind == RawKind.album) i.toAlbumRef(),
        ].take(12).toList();
      }
    }
    // Explore doesn't always carry an albums shelf (e.g. for new visitors);
    // the dedicated new-releases page is a grid of albums and singles.
    final page = await it.browse(browseId: 'FEmusic_new_releases');
    final seen = <String>{};
    return [
      for (final g in [...walk(page, 'gridRenderer'), for (final (_, sh, _) in shelves(page)) sh])
        for (final i in itemsOfShelf(g))
          if (i.kind == RawKind.album && seen.add(i.id)) i.toAlbumRef(),
    ].take(12).toList();
  });

  Future<List<MoodCategory>> moods() => _guard('moods', () async {
    final raw = await it.browse(browseId: 'FEmusic_moods_and_genres');
    final out = <MoodCategory>[];
    for (final b in walk(raw, 'musicNavigationButtonRenderer')) {
      final title = runsText(b['buttonText']);
      final ep = asMap(dig(b, ['clickCommand', 'browseEndpoint']));
      final color = dig(b, ['solid', 'leftStripeColor']);
      if (title.isEmpty || ep == null) continue;
      out.add(MoodCategory(title: title, browseId: ep['browseId']! as String, params: ep['params'] as String? ?? '', colorArgb: color is num ? color.toInt() : null));
    }
    return out;
  });

  Future<List<Shelf>> moodPage(MoodCategory m) => _guard('mood', () async {
    final raw = await it.browse(browseId: m.browseId, params: m.params.isEmpty ? null : m.params);
    return _shelvesFrom(raw);
  });

  // -------------------------------------------------------------- Search

  Future<List<String>> suggestions(String query) => _guard('suggest', () async {
    if (query.trim().isEmpty) return const <String>[];
    final raw = await it.suggestions(query);
    return [
      for (final s in walk(raw, 'searchSuggestionRenderer'))
        if (runsText(s['suggestion']) case final t when t.isNotEmpty) t,
    ].take(8).toList();
  });

  Future<SearchResults> search(String query, {SearchFilter filter = SearchFilter.all, String? continuation}) => _guard('search', () async {
    final key = '${filter.name}|$query|$continuation';
    final cached = _searchCache[key];
    if (cached != null) return cached;
    final raw = await it.search(continuation == null ? query : null, params: continuation == null ? filter.decodedParams : null, continuation: continuation);
    final result = parseSearch(raw);
    // Now and then a good search is answered with an empty page.
    if (!result.isEmpty) _searchCache[key] = result;
    return result;
  });

  /// Splits a search response into typed sections (top result first).
  static SearchResults parseSearch(Map<String, Object?> raw) {
    MediaItem? top;
    final card = walk(raw, 'musicCardShelfRenderer').firstOrNull;
    if (card != null) {
      top = itemFromRenderer({'musicCardShelfRenderer': card})?.toMediaItem();
    }
    final songs = <Track>[];
    final albums = <AlbumRef>[];
    final artists = <ArtistSummary>[];
    final playlists = <PlaylistRef>[];
    final seen = <String>{if (top != null) top.id};
    final all = _allItems(raw, skipCards: true);
    for (final i in all) {
      final m = i.toMediaItem();
      if (m == null || !seen.add(m.id)) continue;
      switch (m) {
        case TrackItem(:final track):
          songs.add(track);
        case AlbumItem(:final album):
          albums.add(album);
        case ArtistItem(:final artist):
          artists.add(artist);
        case PlaylistItem(:final playlist):
          playlists.add(playlist);
      }
    }
    return SearchResults(top: top, songs: songs, albums: albums, artists: artists, playlists: playlists, continuation: findContinuation(raw));
  }

  static List<RawItem> _allItems(Object? raw, {bool skipCards = false}) {
    final out = <RawItem>[];
    for (final key in rendererKeys) {
      if (skipCards && key == 'musicCardShelfRenderer') continue;
      for (final r in walk(raw, key)) {
        if (itemFromRenderer({key: r}) case final i?) out.add(i);
      }
    }
    return out;
  }

  /// Browses [id]. Blocked and removed pages still answer 200, just without a
  /// header or contents, and now and then a good page does too: ask once more,
  /// then say so. An empty answer used to open (and cache) as an empty album.
  Future<J> _page(String id) async {
    for (var i = 0; i < 2; i++) {
      final raw = await it.browse(browseId: id);
      if (raw['contents'] != null || raw['header'] != null) return raw;
    }
    throw NotAvailableFailure(id);
  }

  // --------------------------------------------------------------- Album

  Future<Album> album(String browseId) => _guard('album', () async {
    final cached = _albumCache[browseId];
    if (cached != null) return cached;
    final raw = await _page(browseId);
    final album = parseAlbum(browseId, raw);
    _albumCache[browseId] = album;
    return album;
  });

  static Album parseAlbum(String browseId, Map<String, Object?> raw) {
    J? header;
    for (final k in const ['musicResponsiveHeaderRenderer', 'musicDetailHeaderRenderer']) {
      header = walk(raw, k).firstOrNull;
      if (header != null) break;
    }
    final title = runsText(header?['title']).ifBlank(null) ?? 'Album';
    final artists = <ArtistRef>[];
    for (final k in const ['straplineTextOne', 'straplineTextTwo']) {
      for (final r in runs(header?[k])) {
        final name = (r['text'] as String? ?? '').trim();
        final b = browseIdOf(asMap(r['navigationEndpoint']));
        if (name.isEmpty || name == '•' || name == '&' || name == ',' || looksLikeMetric(name)) continue;
        artists.add(ArtistRef(name, b == null ? null : 'yt:$b'));
      }
      if (artists.isNotEmpty) break;
    }
    final subTexts = [for (final r in runs(header?['subtitle'])) (r['text'] as String? ?? '').trim()];
    int? year;
    for (final t in subTexts) {
      if (RegExp(r'^(19|20)\d{2}$').hasMatch(t)) year = int.parse(t);
    }
    final kind = AlbumKind.parse(subTexts.firstOrNull);
    final art = bestThumbnail(header?['thumbnail']) ?? bestThumbnail(raw['background']);
    final description = runsText(dig(header, ['description', 'musicDescriptionShelfRenderer', 'description'])).ifBlank(null);
    String? playlistId;
    for (final s in walkStrings(raw)) {
      if (s.startsWith('OLAK5uy_')) {
        playlistId = s;
        break;
      }
    }
    final ref = AlbumRef(id: 'yt:$browseId', title: title, artists: artists, year: year, kind: kind, artworkUrl: art);
    var n = 0;
    final seen = <String>{};
    final tracks = <Track>[];
    for (final i in _allItems(raw)) {
      if (!i.isPlayable || !seen.add(i.id)) continue;
      n++;
      if (i.artists.isEmpty) i.artists = artists;
      tracks.add(
        Track(
          id: 'yt:${i.id}',
          title: i.title,
          artists: i.artists,
          albumId: ref.id,
          albumTitle: title,
          durationMs: i.durationMs,
          artworkUrl: art ?? i.thumbnail,
          explicit: i.explicit,
          year: year,
          trackNo: n,
        ),
      );
    }
    return Album(ref: ref, tracks: tracks, description: description, playlistId: playlistId);
  }

  // -------------------------------------------------------------- Artist

  Future<ArtistPage> artist(String channelId) => _guard('artist', () async {
    final cached = _artistCache[channelId];
    if (cached != null) return cached;
    final raw = await _page(channelId);
    final page = parseArtist(channelId, raw);
    _artistCache[channelId] = page;
    return page;
  });

  static ArtistPage parseArtist(String channelId, Map<String, Object?> raw) {
    final header = asMap(raw['header']);
    J? h;
    for (final k in const ['musicImmersiveHeaderRenderer', 'musicVisualHeaderRenderer', 'musicResponsiveHeaderRenderer']) {
      h = asMap(header?[k]);
      if (h != null) break;
    }
    final name = runsText(h?['title']).ifBlank(null) ?? 'Artist';
    final thumb = bestThumbnail(h?['thumbnail']) ?? bestThumbnail(h?['foregroundThumbnail']);
    final description = runsText(h?['description']).ifBlank(null);
    final radio = playlistIdOf(findEndpoint(h?['startRadioButton']) ?? findEndpoint(h?['playButton']));
    final top = <Track>[];
    final albums = <AlbumRef>[];
    final singles = <AlbumRef>[];
    final related = <ArtistSummary>[];
    final videos = <Track>[];
    String? songsBrowseId;
    for (final (title, shelf, key) in shelves(raw)) {
      final t = normalizedTitle(title);
      final items = itemsOfShelf(shelf);
      if (key == 'musicShelfRenderer' && (t.startsWith('songs') || t.startsWith('top songs'))) {
        top.addAll(playableTracks(items).map((i) => i.toTrack()));
        songsBrowseId ??= browseIdOf(findEndpoint(shelf['title']) ?? findEndpoint(shelf['bottomEndpoint']));
      } else if (t.startsWith('albums')) {
        albums.addAll(items.where((i) => i.kind == RawKind.album).map((i) => _withArtist(i.toAlbumRef(), name, channelId)));
      } else if (t.startsWith('singles') || t.startsWith('eps')) {
        singles.addAll(items.where((i) => i.kind == RawKind.album).map((i) => _withArtist(i.toAlbumRef(), name, channelId, single: true)));
      } else if (t.startsWith('fans might also like') || t.startsWith('similar') || t.contains('also like')) {
        related.addAll(items.where((i) => i.kind == RawKind.artist).map((i) => i.toArtist()));
      } else if (t.startsWith('videos')) {
        videos.addAll(playableTracks(items).map((i) => i.toTrack()));
      }
    }
    // Some responses (regions, signed-out sessions) carry no Songs shelf;
    // the artist's music videos are the next best thing to play.
    if (top.isEmpty) top.addAll(videos.take(10));
    return ArtistPage(
      summary: ArtistSummary(id: 'yt:$channelId', name: name, thumbnailUrl: thumb),
      topSongs: top,
      albums: albums,
      singles: singles,
      related: related,
      description: description,
      shuffleOrRadioPlaylistId: radio,
      songsBrowseId: songsBrowseId,
    );
  }

  static AlbumRef _withArtist(AlbumRef a, String name, String channelId, {bool single = false}) => AlbumRef(
    id: a.id,
    title: a.title,
    artists: a.artists.isEmpty ? [ArtistRef(name, 'yt:$channelId')] : a.artists,
    year: a.year,
    kind: single && a.kind == AlbumKind.album ? AlbumKind.single : a.kind,
    artworkUrl: a.artworkUrl,
  );

  // ------------------------------------------------------------ Playlist

  Future<RemotePlaylist> playlist(String playlistId, {String? continuation}) => _guard('playlist', () async {
    final raw = continuation == null ? await _page(playlistId.startsWith('VL') ? playlistId : 'VL$playlistId') : await it.browse(continuation: continuation);
    final header = walk(raw, 'musicResponsiveHeaderRenderer').firstOrNull ?? walk(raw, 'musicDetailHeaderRenderer').firstOrNull ?? walk(raw, 'musicEditablePlaylistDetailHeaderRenderer').firstOrNull;
    final title = runsText(header?['title']).ifBlank(null) ?? 'Playlist';
    final author = runsText(header?['straplineTextOne']).ifBlank(null) ?? runsText(header?['subtitle']).ifBlank(null);
    final tracks = [for (final i in playableTracks(_allItems(raw))) i.toTrack()];
    return RemotePlaylist(
      ref: PlaylistRef(
        id: 'ytpl:${playlistId.startsWith('VL') ? playlistId.substring(2) : playlistId}',
        title: title,
        subtitle: author,
        artworkUrl: bestThumbnail(header?['thumbnail']) ?? tracks.firstOrNull?.artworkUrl,
      ),
      tracks: tracks,
      author: author,
      continuation: findContinuation(dig(raw, ['contents']) ?? raw['continuationContents'] ?? raw['onResponseReceivedActions']),
    );
  });

  /// The playlist, growing page by page: YouTube sends about 100 songs at a
  /// time. A page that fails ends it with what came until then.
  Stream<RemotePlaylist> wholePlaylist(String playlistId) async* {
    final first = await playlist(playlistId);
    yield first;
    yield* _restOf(first);
  }

  /// [p] with all of its songs.
  Future<RemotePlaylist> completePlaylist(RemotePlaylist p) => _restOf(p).fold(p, (_, longer) => longer);

  static const _maxPages = 50;

  Stream<RemotePlaylist> _restOf(RemotePlaylist p) async* {
    var sofar = p;
    for (var i = 0; i < _maxPages && sofar.continuation != null; i++) {
      final RemotePlaylist page;
      try {
        page = await playlist(p.ref.id.replaceFirst('ytpl:', ''), continuation: sofar.continuation);
      } on AppFailure catch (e) {
        Log.w('yt', 'playlist page ${i + 2} failed', e);
        return;
      }
      final have = {for (final t in sofar.tracks) t.id};
      final fresh = page.tracks.where((t) => !have.contains(t.id)).toList();
      if (fresh.isEmpty) return;
      yield sofar = RemotePlaylist(ref: p.ref, tracks: [...sofar.tracks, ...fresh], author: p.author, continuation: page.continuation);
    }
  }

  // ----------------------------------------------------- Next / radio

  /// Watch-next queue (radio). `RDAMVM<videoId>` gives the song radio.
  Future<List<Track>> radio(String videoId, {String? playlistId}) => _guard('radio', () async {
    final raw = await it.next(videoId: videoId, playlistId: playlistId ?? 'RDAMVM$videoId');
    return parsePanel(raw);
  });

  /// Tracks of an album/playlist via its audio playlist id.
  Future<List<Track>> playlistQueue(String playlistId) => _guard('queue', () async {
    final raw = await it.next(playlistId: playlistId);
    return parsePanel(raw);
  });

  static List<Track> parsePanel(Object? raw) {
    final out = <Track>[];
    final seen = <String>{};
    for (final p in walk(raw, 'playlistPanelVideoRenderer')) {
      final vid = p['videoId'] as String? ?? videoIdOf(asMap(p['navigationEndpoint']));
      if (vid == null || !seen.add(vid)) continue;
      final byline = runs(p['longBylineText']);
      final artists = <ArtistRef>[];
      String? albumId;
      String? albumTitle;
      int? year;
      for (final r in byline) {
        final text = (r['text'] as String? ?? '').trim();
        final b = browseIdOf(asMap(r['navigationEndpoint']));
        if (b != null && (b.startsWith('UC') || b.startsWith('MPLA'))) artists.add(ArtistRef(text, 'yt:$b'));
        if (b != null && b.startsWith('MPREb')) {
          albumId = 'yt:$b';
          albumTitle = text;
        }
        if (RegExp(r'^(19|20)\d{2}$').hasMatch(text)) year = int.parse(text);
      }
      if (artists.isEmpty && byline.isNotEmpty) {
        final first = (byline.first['text'] as String? ?? '').trim();
        if (first.isNotEmpty) artists.add(ArtistRef(first));
      }
      out.add(
        Track(
          id: 'yt:$vid',
          title: runsText(p['title']),
          artists: artists,
          albumId: albumId,
          albumTitle: albumTitle,
          durationMs: durationFromTexts([runsText(p['lengthText'])]),
          artworkUrl: bestThumbnail(p['thumbnail']),
          explicit: hasExplicitBadge(p['badges']),
          year: year,
        ),
      );
    }
    return out;
  }

  /// "You might also like" songs for a track (ANM `_related_sync`).
  Future<List<Track>> related(String videoId) => _guard('related', () async {
    final cached = _relatedCache[videoId];
    if (cached != null) return cached;
    final next = await it.next(videoId: videoId);
    String? browseId;
    for (final tab in walk(next, 'tabRenderer')) {
      final ep = asMap(tab['endpoint']) ?? findEndpoint(tab);
      final b = browseIdOf(ep);
      if (b != null && b.startsWith('MPTR')) {
        browseId = b;
        break;
      }
    }
    if (browseId == null) return const <Track>[];
    final raw = await it.browse(browseId: browseId);
    List<RawItem>? chosen;
    for (final (title, shelf, _) in shelves(raw)) {
      final items = itemsOfShelf(shelf);
      if (items.isEmpty || items.any((i) => !i.isPlayable)) continue;
      if (normalizedTitle(title).contains('you might also like')) {
        chosen = items;
        break;
      }
      chosen ??= items;
    }
    final tracks = [
      for (final i in playableTracks(chosen ?? const []))
        if (i.id != videoId) i.toTrack(),
    ].take(20).toList();
    if (tracks.isNotEmpty) _relatedCache[videoId] = tracks;
    return tracks;
  });

  /// Plain lyrics from the watch-next "Lyrics" tab.
  Future<String?> lyrics(String videoId) => _guard('lyrics', () async {
    final next = await it.next(videoId: videoId);
    String? browseId;
    for (final tab in walk(next, 'tabRenderer')) {
      final b = browseIdOf(asMap(tab['endpoint']) ?? findEndpoint(tab));
      if (b != null && b.startsWith('MPLYt')) {
        browseId = b;
        break;
      }
    }
    if (browseId == null) return null;
    final raw = await it.browse(browseId: browseId);
    final shelf = walk(raw, 'musicDescriptionShelfRenderer').firstOrNull;
    final text = runsText(shelf?['description']);
    return text.isEmpty ? null : text;
  });

  void clearCaches() {
    _albumCache.clear();
    _artistCache.clear();
    _searchCache.clear();
    _relatedCache.clear();
  }
}

extension on String {
  String? ifBlank(String? fallback) => trim().isEmpty ? fallback : this;
}
