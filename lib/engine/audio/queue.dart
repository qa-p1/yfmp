import 'dart:math';

import '../models.dart';

enum RepeatMode {
  off,
  all,
  one;

  RepeatMode get next => RepeatMode.values[(index + 1) % 3];
}

/// Where the current playback came from (album, playlist, mix, …).
class QueueContext {
  const QueueContext({required this.type, required this.id, required this.title});

  /// album | playlist | ytplaylist | artist | search | mix | radio | liked |
  /// downloads | local | history | queue
  final String type;
  final String id;
  final String title;

  Json toJson() => {'type': type, 'id': id, 'title': title};
  static QueueContext fromJson(Json j) => QueueContext(type: j['type']! as String, id: j['id']! as String, title: j['title']! as String);
}

enum EntrySource { context, upNext, autoplay }

class _Past {
  const _Past(this.track, this.source, this.contextTracks, this.contextPos);
  final Track track;
  final EntrySource source;

  /// The list that was on then, and the place in it. The place means
  /// nothing in another list.
  final List<Track> contextTracks;
  final int contextPos;
}

/// Which section of the upcoming list an item belongs to.
enum UpcomingSection { upNext, context, autoplay }

class UpcomingItem {
  const UpcomingItem(this.track, this.section, this.indexInSection);
  final Track track;
  final UpcomingSection section;
  final int indexInSection;
}

/// Pure queue model (spec 04 §2–3): `history ← current → upNext +
/// contextRemaining + autoplay`. No I/O; fully unit-tested.
class PlayQueue {
  PlayQueue();

  static const maxSize = 5000;

  QueueContext? context;
  List<Track> _contextTracks = [];
  List<int> _order = [];
  int _contextPos = -1;
  final List<Track> upNext = [];
  final List<Track> autoplay = [];
  final List<_Past> _history = [];
  Track? current;
  EntrySource _currentSource = EntrySource.context;
  bool shuffle = false;
  int seed = 0;
  RepeatMode repeat = RepeatMode.off;

  List<Track> get contextTracks => List.unmodifiable(_contextTracks);
  EntrySource get currentSource => _currentSource;
  bool get isEmpty => current == null;
  int get historyLength => _history.length;

  List<Track> get contextRemaining => [for (var i = _contextPos + 1; i < _order.length; i++) _contextTracks[_order[i]]];

  /// Everything after the current track, in play order.
  List<UpcomingItem> get upcoming => [
    for (var i = 0; i < upNext.length; i++) UpcomingItem(upNext[i], UpcomingSection.upNext, i),
    for (final (i, t) in contextRemaining.indexed) UpcomingItem(t, UpcomingSection.context, i),
    for (var i = 0; i < autoplay.length; i++) UpcomingItem(autoplay[i], UpcomingSection.autoplay, i),
  ];

  int get remainingCount => upNext.length + (_order.length - _contextPos - 1) + autoplay.length;

  List<Track> get playedTracks => [for (final p in _history) p.track];

  /// Replaces the context, keeps Up next, clears autoplay (spec 04 §2).
  void playContext(QueueContext ctx, List<Track> tracks, {int startIndex = 0, bool shuffled = false, int? seed}) {
    if (tracks.isEmpty) return;
    _pushHistory();
    context = ctx;
    _contextTracks = tracks.length > maxSize ? tracks.sublist(0, maxSize) : List.of(tracks);
    autoplay.clear();
    shuffle = shuffled;
    this.seed = seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
    final start = startIndex.clamp(0, _contextTracks.length - 1);
    _order = List.generate(_contextTracks.length, (i) => i);
    if (shuffle) {
      final rest = _order.where((i) => i != start).toList()..shuffle(Random(this.seed));
      _order = [start, ...rest];
      _contextPos = 0;
    } else {
      _contextPos = start;
    }
    current = _contextTracks[_order[_contextPos]];
    _currentSource = EntrySource.context;
  }

  void _pushHistory() {
    final c = current;
    if (c != null) {
      _history.add(_Past(c, _currentSource, _contextTracks, _contextPos));
      if (_history.length > 500) _history.removeAt(0);
    }
  }

  /// Advances. [manual] = user pressed Next (Repeat One then moves on).
  /// Returns the new current track, or null at the end of everything.
  Track? next({bool manual = false}) {
    if (current == null) return null;
    if (repeat == RepeatMode.one && !manual) return current;
    _pushHistory();
    if (upNext.isNotEmpty) {
      current = upNext.removeAt(0);
      _currentSource = EntrySource.upNext;
      return current;
    }
    if (_contextPos + 1 < _order.length) {
      _contextPos++;
      current = _contextTracks[_order[_contextPos]];
      _currentSource = EntrySource.context;
      return current;
    }
    if (repeat != RepeatMode.off && _contextTracks.isNotEmpty) {
      if (shuffle) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        _order = List.generate(_contextTracks.length, (i) => i)..shuffle(Random(seed));
      }
      _contextPos = 0;
      current = _contextTracks[_order[0]];
      _currentSource = EntrySource.context;
      return current;
    }
    if (autoplay.isNotEmpty) {
      current = autoplay.removeAt(0);
      _currentSource = EntrySource.autoplay;
      return current;
    }
    _history.removeLast();
    return null;
  }

  /// Peeks the track that [next] would return without changing state.
  Track? peekNext() {
    if (current == null) return null;
    if (repeat == RepeatMode.one) return current;
    if (upNext.isNotEmpty) return upNext.first;
    if (_contextPos + 1 < _order.length) return _contextTracks[_order[_contextPos + 1]];
    if (repeat == RepeatMode.all && _contextTracks.isNotEmpty && !shuffle) return _contextTracks[_order.first];
    if (autoplay.isNotEmpty) return autoplay.first;
    return null;
  }

  /// Goes back one track (the 3-second rule lives in the controller).
  Track? previous() {
    if (_history.isEmpty) return current;
    final c = current;
    final wasContext = _currentSource == EntrySource.context;
    if (c != null && !wasContext) {
      // Put it back so it plays again after the one we return to.
      (_currentSource == EntrySource.autoplay ? autoplay : upNext).insert(0, c);
    }
    final p = _history.removeLast();
    current = p.track;
    _currentSource = p.source;
    if (!identical(p.contextTracks, _contextTracks)) {
      // A song from before this list: the list stays, and the song just
      // left is its next one.
      if (wasContext && _contextPos >= 0) _contextPos--;
      return current;
    }
    var pos = p.contextPos.clamp(-1, _order.length - 1);
    if (p.source == EntrySource.context && (pos < 0 || !identical(_contextTracks[_order[pos]], p.track))) {
      // Shuffled or edited since: find where the song is now.
      final now = _order.indexWhere((i) => identical(_contextTracks[i], p.track));
      if (now >= 0) pos = now;
    }
    _contextPos = pos;
    return current;
  }

  void playNext(List<Track> tracks) => upNext.insertAll(0, tracks);

  /// More songs of the list [ctx], which came later than its start.
  void extendContext(QueueContext ctx, List<Track> tracks) {
    if (!identical(context, ctx) || tracks.isEmpty) return;
    final from = _contextTracks.length;
    final more = tracks.take(max(0, maxSize - from)).toList();
    // The same list object: songs already played know it.
    _contextTracks.addAll(more);
    final played = _order.sublist(0, _contextPos + 1);
    final rest = [..._order.sublist(_contextPos + 1), for (var i = 0; i < more.length; i++) from + i];
    if (shuffle) rest.shuffle(Random(seed));
    _order = [...played, ...rest];
  }

  void addToQueue(List<Track> tracks) {
    final room = maxSize - remainingCount;
    if (room <= 0) return;
    upNext.addAll(tracks.take(room));
  }

  /// Jumps to an upcoming item. Earlier Up next/autoplay items in the same
  /// section are dropped; Up next survives a jump into the context.
  Track? skipTo(UpcomingItem item) {
    _pushHistory();
    switch (item.section) {
      case UpcomingSection.upNext:
        upNext.removeRange(0, item.indexInSection);
        current = upNext.removeAt(0);
        _currentSource = EntrySource.upNext;
      case UpcomingSection.context:
        _contextPos += item.indexInSection + 1;
        current = _contextTracks[_order[_contextPos]];
        _currentSource = EntrySource.context;
      case UpcomingSection.autoplay:
        _contextPos = _order.length - 1;
        upNext.clear();
        autoplay.removeRange(0, item.indexInSection);
        current = autoplay.removeAt(0);
        _currentSource = EntrySource.autoplay;
    }
    return current;
  }

  /// Takes [item] out. The function given back puts it where it was, or as
  /// near as the queue has moved on since.
  void Function() remove(UpcomingItem item) {
    final i = item.indexInSection;
    void Function() from(List<Track> l) {
      final t = l.removeAt(i);
      return () => l.insert(min(i, l.length), t);
    }

    switch (item.section) {
      case UpcomingSection.upNext:
        return from(upNext);
      case UpcomingSection.autoplay:
        return from(autoplay);
      case UpcomingSection.context:
        final at = _contextPos + 1 + i;
        final list = _contextTracks;
        final n = _order.removeAt(at);
        return () {
          // Another list since: it comes next instead.
          if (!identical(list, _contextTracks)) return upNext.insert(0, item.track);
          if (!_order.contains(n)) _order.insert(at.clamp(_contextPos + 1, _order.length), n);
        };
    }
  }

  /// Moves within one section (the UI only allows same-section drags).
  void move(UpcomingSection section, int from, int to) {
    void mv<T>(List<T> l, int offset) {
      final x = l.removeAt(offset + from);
      l.insert(offset + to.clamp(0, l.length - offset), x);
    }

    switch (section) {
      case UpcomingSection.upNext:
        mv(upNext, 0);
      case UpcomingSection.context:
        mv(_order, _contextPos + 1);
      case UpcomingSection.autoplay:
        mv(autoplay, 0);
    }
  }

  /// Empties Up next only and returns what was there (for Undo).
  List<Track> clearUpNext() {
    final out = [...upNext];
    upNext.clear();
    return out;
  }

  /// Drops repeats of the current song and of anything earlier in the
  /// upcoming order. Returns how many were removed.
  int removeDuplicates() {
    final seen = <String>{?current?.id};
    var n = 0;
    upNext.removeWhere((t) {
      final dupe = !seen.add(t.id);
      if (dupe) n++;
      return dupe;
    });
    final keep = <int>[];
    for (var i = _contextPos + 1; i < _order.length; i++) {
      if (seen.add(_contextTracks[_order[i]].id)) {
        keep.add(_order[i]);
      } else {
        n++;
      }
    }
    _order = [..._order.sublist(0, _contextPos + 1), ...keep];
    autoplay.removeWhere((t) {
      final dupe = !seen.add(t.id);
      if (dupe) n++;
      return dupe;
    });
    return n;
  }

  void clearUpcoming() {
    upNext.clear();
    autoplay.clear();
    _order = _order.sublist(0, _contextPos + 1);
  }

  /// Shuffle on: shuffles the remaining context (seeded); Up next untouched.
  /// Off: restores the original order after the current context track.
  void setShuffle(bool on) {
    if (on == shuffle || _contextTracks.isEmpty) {
      shuffle = on;
      return;
    }
    shuffle = on;
    final played = _order.sublist(0, _contextPos + 1);
    if (on) {
      seed = DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
      final rest = _order.sublist(_contextPos + 1)..shuffle(Random(seed));
      _order = [...played, ...rest];
    } else {
      final anchor = _contextPos >= 0 ? _order[_contextPos] : -1;
      _order = List.generate(_contextTracks.length, (i) => i);
      _contextPos = anchor;
    }
  }

  void setAutoplay(List<Track> tracks) {
    autoplay
      ..clear()
      ..addAll(tracks);
  }

  /// Ids of tracks currently queued or played, for autoplay de-duplication.
  Set<String> knownIds() => {?current?.id, for (final p in _history) p.track.id, for (final u in upcoming) u.track.id};

  Json toJson() => {
    'context': context?.toJson(),
    'tracks': [for (final t in _contextTracks) t.toJson()],
    'order': _order,
    'pos': _contextPos,
    'upNext': [for (final t in upNext) t.toJson()],
    'autoplay': [for (final t in autoplay) t.toJson()],
    'current': current?.toJson(),
    'src': _currentSource.name,
    'shuffle': shuffle,
    'seed': seed,
    'repeat': repeat.name,
  };

  static PlayQueue fromJson(Json j) {
    final q = PlayQueue();
    final ctx = j['context'];
    q
      ..context = ctx is Map ? QueueContext.fromJson(ctx.cast()) : null
      .._contextTracks = [for (final t in j['tracks']! as List<Object?>) Track.fromJson((t! as Map).cast())]
      .._order = (j['order']! as List<Object?>).cast<int>().toList()
      .._contextPos = j['pos']! as int
      ..shuffle = j['shuffle'] as bool? ?? false
      ..seed = j['seed'] as int? ?? 0
      ..repeat = RepeatMode.values.byName(j['repeat'] as String? ?? 'off')
      .._currentSource = EntrySource.values.byName(j['src'] as String? ?? 'context');
    q.upNext.addAll([for (final t in j['upNext']! as List<Object?>) Track.fromJson((t! as Map).cast())]);
    q.autoplay.addAll([for (final t in j['autoplay']! as List<Object?>) Track.fromJson((t! as Map).cast())]);
    final cur = j['current'];
    q.current = cur is Map ? Track.fromJson(cur.cast()) : null;
    if (q._order.any((i) => i < 0 || i >= q._contextTracks.length)) {
      q._order = List.generate(q._contextTracks.length, (i) => i);
    }
    q._contextPos = q._contextPos.clamp(-1, q._order.length - 1);
    return q;
  }
}
