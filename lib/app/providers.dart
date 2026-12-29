import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/src/providers/future_provider.dart';
import 'package:riverpod/src/providers/stream_provider.dart';

import '../core/utils/format.dart';
import '../data/db/database.dart';
import '../data/repositories/playlist_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../engine/audio/playback_state.dart';
import '../engine/insights/insights.dart';
import '../engine/models.dart';
import '../engine/recommendations/home_feed.dart';
import '../engine/recommendations/home_order.dart';
import '../engine/recommendations/mixes.dart';
import '../engine/recommendations/palette.dart';
import '../engine/recommendations/personal_home.dart';
import '../engine/sync/connect/connect_service.dart';
import '../engine/sync/sync_engine.dart';
import '../engine/update/update_checker.dart';
import '../engine/youtube/regions.dart';
import '../engine/youtube/youtube_music.dart';
import 'services.dart';

/// Overridden in `main()` with the booted services.
final servicesProvider = Provider<AppServices>((ref) => throw UnimplementedError('servicesProvider not overridden'));

Stream<T> _startWith<T>(T first, Stream<T> rest) async* {
  yield first;
  yield* rest;
}

// ---------------------------------------------------------------- player

final playbackProvider = StreamProvider<PlaybackState>((ref) {
  final p = ref.watch(servicesProvider).player;
  return _startWith(p.state, p.states);
});

final positionProvider = StreamProvider<PositionState>((ref) {
  final p = ref.watch(servicesProvider).player;
  return _startWith(p.position, p.positions);
});

/// The current track only, so most widgets don't rebuild on every state.
final currentTrackProvider = Provider<Track?>((ref) => ref.watch(playbackProvider.select((s) => s.value?.track)));

// ------------------------------------------------------------- settings

/// Ticks on every settings change; read values with `settings.get`.
final settingsTickProvider = StreamProvider<int>((ref) => settingsTicks(ref.watch(servicesProvider).settings.changes));

/// A new number for every change. The changed key alone won't do: Riverpod
/// skips a value equal to the last one, so changing the same setting twice in
/// a row (light, then dark) would leave the app showing the first change.
Stream<int> settingsTicks(Stream<String> changes) {
  var n = 0;
  return _startWith(0, changes.map((_) => ++n));
}

// --------------------------------------------------------------- library

final likedIdsProvider = StreamProvider<Set<String>>((ref) => ref.watch(servicesProvider).library.watchLikedIds());
final likedTracksProvider = StreamProvider<List<Track>>((ref) => ref.watch(servicesProvider).library.watchLiked());
final savedAlbumIdsProvider = StreamProvider<Set<String>>((ref) => ref.watch(servicesProvider).library.watchSavedAlbumIds());
final savedAlbumsProvider = StreamProvider<List<AlbumRef>>((ref) => ref.watch(servicesProvider).library.watchSavedAlbums());
final followedIdsProvider = StreamProvider<Set<String>>((ref) => ref.watch(servicesProvider).library.watchFollowedIds());
final followedArtistsProvider = StreamProvider<List<ArtistSummary>>((ref) => ref.watch(servicesProvider).library.watchFollowedArtists());
final playlistsProvider = StreamProvider<List<PlaylistSummary>>((ref) => ref.watch(servicesProvider).playlists.watchAll());
final StreamProviderFamily<PlaylistRow?, String> playlistRowProvider = StreamProvider.family<PlaylistRow?, String>((ref, id) => ref.watch(servicesProvider).playlists.watchOne(id));
final StreamProviderFamily<List<PlaylistEntry>, String> playlistItemsProvider = StreamProvider.family<List<PlaylistEntry>, String>((ref, id) => ref.watch(servicesProvider).playlists.watchItems(id));
final recentTracksProvider = StreamProvider<List<Track>>((ref) => ref.watch(servicesProvider).library.watchRecentTracks());
final searchHistoryProvider = StreamProvider<List<SearchHistoryRow>>((ref) => ref.watch(servicesProvider).library.watchSearchHistory());
final downloadsProvider = StreamProvider<List<DownloadRow>>((ref) => ref.watch(servicesProvider).downloads.watchAll());
final downloadMapProvider = StreamProvider<Map<String, DownloadRow>>((ref) => ref.watch(servicesProvider).downloads.watchMap());
final localTracksProvider = StreamProvider<List<Track>>((ref) => ref.watch(servicesProvider).local.watchTracks());
final localFoldersProvider = StreamProvider<List<LocalFolderRow>>((ref) => ref.watch(servicesProvider).local.watchFolders());
final StreamProviderFamily<List<BookmarkRow>, String> bookmarksProvider = StreamProvider.family<List<BookmarkRow>, String>((ref, id) => ref.watch(servicesProvider).library.watchBookmarks(id));
final eqPresetsProvider = StreamProvider<List<EqPresetRow>>((ref) => ref.watch(servicesProvider).library.watchEqPresets());

/// Downloaded tracks with metadata, newest first.
final downloadedTracksProvider = FutureProvider<List<Track>>((ref) async {
  final rows = await ref.watch(downloadsProvider.future);
  final done = rows.where((r) => r.state == 'done').map((r) => r.trackId).toList();
  return ref.read(servicesProvider).library.tracksByIds(done);
});

// --------------------------------------------------------------- network

final onlineProvider = StreamProvider<bool>((ref) {
  final c = ref.watch(servicesProvider).connectivity;
  return _startWith(c.online, c.changes);
});

/// One quick retry for a failed provider, then the error shows with its
/// Try again button. Riverpod's default retries for about 40 seconds, and
/// all that time an offline page sat on a loading skeleton.
Duration? providerRetry(int retryCount, Object error) => retryCount < 1 ? const Duration(milliseconds: 600) : null;

class HomeController extends AsyncNotifier<HomeFeed> {
  @override
  Future<HomeFeed> build() async {
    final s = ref.watch(servicesProvider);
    // Opened offline: catch up as soon as the internet is back.
    ref.listen(onlineProvider, (was, now) async {
      if (was?.value == false && now.value == true && await s.home.isStale()) await refresh(silent: true);
    });
    final cached = await s.home.cached();
    if (cached != null) {
      if (await s.home.isStale()) unawaited(refresh(silent: true));
      return cached;
    }
    return _fetch();
  }

  Future<HomeFeed> _fetch() async {
    final s = ref.read(servicesProvider);
    final recent = await s.library.watchRecentTracks(limit: 5).first;
    final followed = await s.library.watchFollowedArtists().first;
    final seeds = await s.library.tasteSeeds();
    final artists = {for (final a in followed) a.id, for (final x in seeds) x.artistId}.toList();
    return s.home.refresh(s.region, recent: recent, seedArtistIds: artists);
  }

  /// Refreshes in place; on failure the previous feed stays on screen.
  Future<void> refresh({bool silent = false}) async {
    try {
      state = AsyncData(await _fetch());
    } on Object catch (e, st) {
      if (!state.hasValue) state = AsyncError<HomeFeed>(e, st);
      if (!silent) rethrow;
    }
  }
}

final homeProvider = AsyncNotifierProvider<HomeController, HomeFeed>(HomeController.new);

final mixesProvider = FutureProvider<List<Mix>>((ref) async {
  final s = ref.watch(servicesProvider);
  final mixes = await s.mixes.load();
  final taste = await s.taste.profile();
  return [
    for (final m in mixes)
      if (m.tracks.where((t) => !taste.hides(t)).toList() case final kept when kept.isNotEmpty) Mix(id: m.id, title: m.title, subtitle: m.subtitle, tracks: kept),
  ];
});

/// Home's personal sections: new from your artists, Because you play,
/// Artists you might like. Built once a day.
final personalHomeProvider = FutureProvider<PersonalHome>((ref) => ref.watch(servicesProvider).personal.load());

/// How you use Home, for its learned order (this device only).
final homeUsageProvider = FutureProvider<HomeUsage>((ref) async {
  final raw = await ref.watch(servicesProvider).db.kvGet('home_usage_v1');
  if (raw == null) return const HomeUsage();
  try {
    return HomeUsage.fromJson((jsonDecode(raw) as Map).cast()).pruned(DateTime.now().millisecondsSinceEpoch);
  } on Object {
    return const HomeUsage();
  }
});

final todaysPicksProvider = FutureProvider<List<TodaysPick>>((ref) async {
  final s = ref.watch(servicesProvider);
  final feed = await ref.watch(homeProvider.future);
  return s.mixes.todaysPicks(region: chartRegions[s.region] ?? s.region, regionAlbums: feed.newReleases, trending: [...feed.regional, ...feed.global]);
});

final FutureProviderFamily<Album, String> albumProvider = FutureProvider.autoDispose.family<Album, String>((ref, id) async {
  final s = ref.watch(servicesProvider);
  final a = await s.yt.album(id.startsWith('yt:') ? id.substring(3) : id);
  await s.library.upsertAlbum(a.ref, trackCount: a.tracks.length);
  return a;
});

final FutureProviderFamily<ArtistPage, String> artistProvider = FutureProvider.autoDispose.family<ArtistPage, String>(
  (ref, id) => ref.watch(servicesProvider).yt.artist(id.startsWith('yt:') ? id.substring(3) : id),
);

/// Shows the first page at once and grows until the playlist is whole.
final StreamProviderFamily<RemotePlaylist, String> remotePlaylistProvider = StreamProvider.autoDispose.family<RemotePlaylist, String>(
  (ref, id) => ref.watch(servicesProvider).yt.wholePlaylist(id.startsWith('ytpl:') ? id.substring(5) : id),
);

final FutureProviderFamily<List<Shelf>, MoodCategory> moodPageProvider = FutureProvider.autoDispose.family<List<Shelf>, MoodCategory>((ref, m) => ref.watch(servicesProvider).yt.moodPage(m));

typedef SearchArgs = ({String query, SearchFilter filter});

final FutureProviderFamily<SearchResults, SearchArgs> searchProvider = FutureProvider.autoDispose.family<SearchResults, SearchArgs>(
  (ref, a) => ref.watch(servicesProvider).yt.search(a.query, filter: a.filter),
);

final FutureProviderFamily<List<String>, String> suggestionsProvider = FutureProvider.autoDispose.family<List<String>, String>((ref, q) async {
  if (q.trim().isEmpty) return const [];
  await Future<void>.delayed(const Duration(milliseconds: 250));
  return ref.read(servicesProvider).yt.suggestions(q);
});

final FutureProviderFamily<List<Track>, String> librarySearchProvider = FutureProvider.autoDispose.family<List<Track>, String>(
  (ref, q) => q.trim().isEmpty ? Future.syncValue(const []) : ref.watch(servicesProvider).library.searchLibrary(q),
);

final FutureProviderFamily<List<Track>, String> relatedProvider = FutureProvider.autoDispose.family<List<Track>, String>((ref, videoId) => ref.watch(servicesProvider).yt.related(videoId));

final FutureProviderFamily<Lyrics?, Track> lyricsProvider = FutureProvider.autoDispose.family<Lyrics?, Track>((ref, t) => ref.watch(servicesProvider).lyrics.forTrack(t));

final FutureProviderFamily<ArtPalette?, String> paletteProvider = FutureProvider.family<ArtPalette?, String>((ref, url) => ref.watch(servicesProvider).palettes.forUrl(url));

final FutureProviderFamily<Insights, InsightsPeriod> insightsProvider = FutureProvider.autoDispose.family<Insights, InsightsPeriod>((ref, p) => ref.watch(servicesProvider).insights.compute(p));
// The You page stays alive behind the others, so this one has to follow the music.
final StreamProvider<int> weekMinutesProvider = StreamProvider.autoDispose<int>((ref) => ref.watch(servicesProvider).insights.watchWeekMinutes());

final FutureProvider<List<(HistoryRow, Track?)>> historyProvider = FutureProvider.autoDispose<List<(HistoryRow, Track?)>>((ref) async {
  final s = ref.watch(servicesProvider);
  // A song that starts while the page is open comes on top.
  final more = s.library.watchHistoryCount().skip(1).listen((_) => ref.invalidateSelf());
  ref.onDispose(more.cancel);
  final rows = (await s.library.historySince(0)).reversed.take(500).toList();
  final tracks = {
    for (final t in await s.library.tracksByIds({for (final r in rows) r.trackId}.toList())) t.id: t,
  };
  return [for (final r in rows) (r, tracks[r.trackId])];
});

// ----------------------------------------------------------- sync, update

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final s = ref.watch(servicesProvider).sync;
  return _startWith(s.status, s.statuses);
});

final devicesProvider = StreamProvider<List<RemoteDevice>>((ref) {
  final c = ref.watch(servicesProvider).connect;
  return _startWith(c.devices, c.deviceStream);
});

final targetDeviceProvider = StreamProvider<String?>((ref) {
  final c = ref.watch(servicesProvider).connect;
  return _startWith(c.target, c.targetStream);
});

final updateProvider = FutureProvider<AvailableUpdate?>((ref) async {
  final s = ref.watch(servicesProvider);
  // With automatic checks off, only a tap on Check for updates asks GitHub.
  if (!s.settings.get(Settings.autoUpdateCheck)) return s.updates.lastFound(beta: s.settings.get(Settings.betaBuilds));
  try {
    return await s.updates.check(beta: s.settings.get(Settings.betaBuilds));
  } on UpdateCheckFailed {
    // Offline: keep showing what the last good check found.
    final last = await s.updates.lastFound(beta: s.settings.get(Settings.betaBuilds));
    if (last != null) return last;
    rethrow;
  }
});

final FutureProvider<Map<String, int>> storageUsageProvider = FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final s = ref.watch(servicesProvider);
  return {
    'Downloads': await s.downloads.totalBytes(),
    'Stream cache': await s.cache.cacheBytes(),
    'Artwork': await dirSize(s.dirs.art.path) + await dirSize(s.dirs.artCache.path) + await dirSize(s.dirs.artKept.path),
    'Logs': await dirSize(s.dirs.logs.path),
  };
});
