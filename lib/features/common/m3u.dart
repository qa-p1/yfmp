import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import '../../engine/models.dart';
import 'toast.dart';

/// Builds an extended M3U playlist (ANM parity). Local and downloaded songs
/// point at their files; streamed songs at their YouTube Music page, which
/// other players can open but YFMP never hands out stream URLs.
String buildM3u(String name, List<Track> tracks, {Map<String, String> files = const {}}) {
  String clean(String s) => s.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
  final b = StringBuffer('#EXTM3U\n#PLAYLIST:${clean(name)}\n');
  for (final t in tracks) {
    final secs = t.durationMs == null ? -1 : (t.durationMs! / 1000).round();
    final who = clean(t.artistLine);
    b.writeln('#EXTINF:$secs,${who.isEmpty ? '' : '$who - '}${clean(t.title)}');
    final file = files[t.id] ?? t.localPath;
    if (file != null && file.isNotEmpty) {
      b.writeln(file);
    } else if (t.videoId != null) {
      b.writeln('https://music.youtube.com/watch?v=${t.videoId}');
    }
  }
  return b.toString();
}

/// A safe file name from a playlist name.
String m3uFileName(String name) {
  final base = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '').trim();
  return '${base.isEmpty ? 'playlist' : base}.m3u8';
}

/// Asks where to save, then writes the file. Falls back to the clipboard
/// when the platform can't save files at all.
Future<void> exportM3u(String name, List<Track> tracks, {Map<String, String> files = const {}}) async {
  if (tracks.isEmpty) return showToast('Nothing to export');
  final text = buildM3u(
    name,
    tracks,
    files: {
      for (final e in files.entries)
        if (File(e.value).existsSync()) e.key: e.value,
    },
  );
  try {
    final out = await FilePicker.saveFile(dialogTitle: 'Export playlist', fileName: m3uFileName(name), mimeType: 'audio/x-mpegurl', bytes: Uint8List.fromList(utf8.encode(text)));
    if (out != null) showToast('Exported ${tracks.length} songs');
    return; // null = cancelled
  } on Object {
    // fall through to the clipboard
  }
  await Clipboard.setData(ClipboardData(text: text));
  showToast('Playlist copied as M3U');
}
