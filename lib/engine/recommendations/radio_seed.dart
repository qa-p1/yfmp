import 'dart:math';

import '../models.dart';

/// The song "Play something you love" starts a radio from: a random liked
/// song; with no likes, a top song of an artist you picked; then something
/// you played. Only songs that can start a radio (not your own files), and
/// not [avoid] (the last pick) when there is another choice.
Track? pickRadioSeed({required List<Track> liked, required List<Track> artistTop, required List<Track> recent, Random? rnd, String? avoid}) {
  final r = rnd ?? Random();
  for (final pool in [liked, artistTop, recent]) {
    final ok = [
      for (final t in pool)
        if (t.videoId != null) t,
    ];
    if (ok.isEmpty) continue;
    final fresh = ok.where((t) => t.id != avoid).toList();
    final from = fresh.isEmpty ? ok : fresh;
    return from[r.nextInt(from.length)];
  }
  return null;
}
