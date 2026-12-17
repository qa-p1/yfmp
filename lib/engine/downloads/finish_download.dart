import 'dart:io';
import 'dart:isolate';

import '../../core/logging/log.dart';
import '../models.dart';
import '../native/yfmp_core.dart';

/// What a finished download becomes: an `.opus` (remuxed from YouTube's
/// WebM, no re-encode) or the original `.m4a`, tagged with the song's
/// details, cover, lyrics and loudness.
class FinishedFile {
  const FinishedFile(this.path, this.format, {this.tagged = false});
  final String path;
  final String format;
  final bool tagged;
}

/// Tags for [t]. [lyrics] is LRC text (synced) or plain text.
TrackTags tagsFor(Track t, {String? lyrics, String? coverPath}) => TrackTags(
  title: t.title,
  artists: [for (final a in t.artists) a.name],
  album: t.albumTitle,
  albumArtist: t.artists.firstOrNull?.name,
  year: t.year,
  trackNo: t.trackNo,
  discNo: t.discNo,
  lyrics: lyrics,
  coverPath: coverPath,
  // YouTube's loudness is relative to -14 LUFS; ReplayGain 2.0 aims at -18.
  replayGainDb: t.loudnessDb == null ? null : -t.loudnessDb! - 4,
  comment: 'https://music.youtube.com/watch?v=${t.id}',
);

/// Lyrics as LRC when synced, else plain text.
String? lyricsText(Lyrics? l) {
  if (l == null) return null;
  if (l.synced) {
    String ts(int ms) => '${(ms ~/ 60000).toString().padLeft(2, '0')}:${(ms % 60000 / 1000).toStringAsFixed(2).padLeft(5, '0')}';
    return [for (final x in l.lines) '[${ts(x.startMs)}]${x.text}'].join('\n');
  }
  return l.plain;
}

/// Remuxes and tags [path] off the UI isolate. Never throws: on any native
/// problem the file stays as it is, untagged.
Future<FinishedFile> finishDownload(String path, TrackTags tags) => Isolate.run(() => _finish(path, tags));

FinishedFile _finish(String path, TrackTags tags) {
  var out = path;
  var format = path.endsWith('.webm') ? 'webm' : 'm4a';
  if (!NativeCore.available) return FinishedFile(out, format);
  if (path.endsWith('.webm')) {
    final opus = '${path.substring(0, path.length - 5)}.opus';
    final err = NativeCore.remuxWebmToOgg(path, opus);
    if (err == null) {
      File(path).deleteSync();
      out = opus;
      format = 'opus';
    } else {
      Log.w('download', 'remux failed, keeping WebM: $err');
    }
  }
  final err = NativeCore.writeTags(out, tags);
  if (err != null) Log.w('download', 'tagging failed: $err');
  return FinishedFile(out, format, tagged: err == null);
}
