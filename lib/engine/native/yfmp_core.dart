// ignore_for_file: non_constant_identifier_names
// Bindings to yfmp_core (native/, Rust), built by hook/build.dart. The
// asset id is this library's URI, so @Native resolves without an assetId.
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../../core/logging/log.dart';

@Native<Pointer<Char> Function(Pointer<Char>, Pointer<Char>)>()
external Pointer<Char> yfmp_remux_webm_to_ogg(Pointer<Char> input, Pointer<Char> output);

@Native<Pointer<Char> Function(Pointer<Char>, Pointer<Char>)>()
external Pointer<Char> yfmp_write_tags(Pointer<Char> path, Pointer<Char> json);

@Native<Void Function(Pointer<Char>)>()
external void yfmp_free_string(Pointer<Char> s);

@Native<Uint32 Function()>()
external int yfmp_core_version();

/// Tags written into a downloaded file (see native/src/tags.rs).
class TrackTags {
  const TrackTags({
    this.title,
    this.artists = const [],
    this.album,
    this.albumArtist,
    this.year,
    this.trackNo,
    this.trackTotal,
    this.discNo,
    this.lyrics,
    this.coverPath,
    this.replayGainDb,
    this.comment,
  });
  final String? title;
  final List<String> artists;
  final String? album;
  final String? albumArtist;
  final int? year;
  final int? trackNo;
  final int? trackTotal;
  final int? discNo;
  final String? lyrics;
  final String? coverPath;
  final double? replayGainDb;
  final String? comment;

  Map<String, Object?> toJson() => {
    'title': ?title,
    if (artists.isNotEmpty) 'artists': artists,
    'album': ?album,
    'albumArtist': ?albumArtist,
    'year': ?year,
    'trackNo': ?trackNo,
    'trackTotal': ?trackTotal,
    'discNo': ?discNo,
    'lyrics': ?lyrics,
    'coverPath': ?coverPath,
    'replayGainDb': ?replayGainDb,
    'comment': ?comment,
  };
}

/// Calls into yfmp_core. Every call returns an error message or null, and
/// never throws: if the native library is missing on some platform, the
/// download is kept untagged rather than failing.
class NativeCore {
  NativeCore._();

  static bool? _available;

  /// Whether the native library loaded and speaks our ABI.
  static bool get available {
    return _available ??= () {
      try {
        return yfmp_core_version() == 1;
      } on Object catch (e) {
        Log.w('native', 'yfmp_core unavailable', e);
        return false;
      }
    }();
  }

  static String? _call(Pointer<Char> Function(Pointer<Char>, Pointer<Char>) f, String a, String b) {
    if (!available) return 'native core unavailable';
    final pa = _cstr(a);
    final pb = _cstr(b);
    try {
      final r = f(pa, pb);
      if (r == nullptr) return null;
      final msg = _read(r);
      yfmp_free_string(r);
      return msg;
    } finally {
      _free(pa);
      _free(pb);
    }
  }

  /// Rewrites WebM/Opus at [input] as Ogg Opus at [output] (no re-encode).
  static String? remuxWebmToOgg(String input, String output) => _call(yfmp_remux_webm_to_ogg, input, output);

  /// Writes [tags] into the audio file at [path].
  static String? writeTags(String path, TrackTags tags) => _call(yfmp_write_tags, path, jsonEncode(tags.toJson()));

  static Pointer<Char> _cstr(String s) => s.toNativeUtf8().cast();

  static void _free(Pointer<Char> p) => malloc.free(p);

  static String _read(Pointer<Char> p) => p.cast<Utf8>().toDartString();
}
