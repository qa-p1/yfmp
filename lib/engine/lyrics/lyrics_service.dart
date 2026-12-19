import '../../core/logging/log.dart';
import '../../data/repositories/cache_repository.dart';
import '../../data/repositories/library_repository.dart';
import '../models.dart';
import '../youtube/youtube_music.dart';
import 'lrc.dart';
import 'lrclib.dart';

/// Lyrics resolution order (spec 04 §9): your edit → cache → lrclib get →
/// lrclib search → YouTube lyrics tab. Found: cached 30 days; not found:
/// cached 7 days, then retried.
class LyricsService {
  LyricsService({required this.library, required this.cache, required this.lrclib, required this.yt});

  final LibraryRepository library;
  final CacheRepository cache;
  final LrcLib lrclib;
  final YouTubeMusic yt;

  static const _found = Duration(days: 30);
  static const _notFound = Duration(days: 7);

  static Lyrics _build(String text, {required String provider, bool edited = false}) {
    if (looksLikeLrc(text)) {
      final lines = parseLrc(text);
      if (lines.isNotEmpty) return Lyrics(provider: provider, lines: lines, plain: text, userEdited: edited);
    }
    return Lyrics(provider: provider, plain: text, userEdited: edited);
  }

  Future<Lyrics?> forTrack(Track t, {bool refresh = false}) async {
    final edit = await library.lyricsEdit(t.id);
    if (edit != null) return _build(edit.body, provider: 'You', edited: true);

    if (!refresh) {
      final c = await cache.lyrics(t.id);
      if (c != null) {
        final age = DateTime.now().millisecondsSinceEpoch - c.fetchedAt;
        if (c.notFound && age < _notFound.inMilliseconds) return null;
        if (!c.notFound && c.body != null && age < _found.inMilliseconds) {
          return _build(c.body!, provider: c.provider);
        }
      }
    }

    String? text;
    var provider = 'LRCLIB';
    // A lookup that failed (offline, timeout) isn't a "no lyrics": it
    // isn't cached, and the page offers to try again.
    var unreachable = false;
    final artist = t.primaryArtist;
    if (artist != null) {
      try {
        text = await lrclib.find(title: t.title, artist: artist, album: t.albumTitle, durationSec: t.durationMs == null ? null : (t.durationMs! / 1000).round());
      } on LyricsUnreachable {
        unreachable = true;
      }
    }
    if (text == null && t.videoId != null) {
      try {
        text = await yt.lyrics(t.videoId!);
        provider = 'YouTube Music';
      } on Object catch (e) {
        Log.i('lyrics', 'youtube lyrics failed: $e');
        unreachable = true;
      }
    }
    if (text == null && unreachable) throw const LyricsUnreachable();
    await cache.putLyrics(t.id, text: text, lrc: text != null && looksLikeLrc(text), provider: provider);
    return text == null ? null : _build(text, provider: provider);
  }

  Future<void> saveEdit(Track t, String text) => library.saveLyricsEdit(t.id, lrc: looksLikeLrc(text), text: text);

  Future<void> restoreOriginal(Track t) => library.deleteLyricsEdit(t.id);
}
