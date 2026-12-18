/// What Home remembers about how you use it: when you last played from each
/// section, and when each section first showed up. On this device only.
class HomeUsage {
  const HomeUsage({this.uses = const {}, this.firstSeen = const {}});

  /// Section id → times (ms since epoch) you started something from it.
  final Map<String, List<int>> uses;
  final Map<String, int> firstSeen;

  static const int _keep = 60 * 86400000;

  HomeUsage recorded(String section, int nowMs) => HomeUsage(
    uses: {
      ...uses,
      section: [...?uses[section], nowMs],
    },
    firstSeen: firstSeen,
  );

  HomeUsage seen(Iterable<String> sections, int nowMs) => HomeUsage(
    uses: uses,
    firstSeen: {
      for (final s in sections) s: nowMs,
      ...firstSeen,
    },
  );

  HomeUsage pruned(int nowMs) => HomeUsage(
    uses: {
      for (final e in uses.entries)
        if (e.value.where((t) => t >= nowMs - _keep).toList() case final kept when kept.isNotEmpty) e.key: kept,
    },
    firstSeen: firstSeen,
  );

  Map<String, Object?> toJson() => {'uses': uses, 'seen': firstSeen};

  static HomeUsage fromJson(Map<String, Object?> j) => HomeUsage(
    uses: {
      for (final e in ((j['uses'] as Map?) ?? const {}).entries) e.key as String: [for (final t in e.value as List<Object?>) (t! as num).toInt()],
    },
    firstSeen: {for (final e in ((j['seen'] as Map?) ?? const {}).entries) e.key as String: (e.value! as num).toInt()},
  );
}

/// Orders Home's sections by how you use them: Quick picks always first,
/// then the sections you played from most in the last two weeks, the rest
/// in their usual order. A section you haven't played from in three weeks,
/// after it has been around that long, is tucked away under "Show more".
/// Quick picks and Jump back in are never tucked away.
({List<String> visible, List<String> hidden}) orderHomeSections(List<String> available, HomeUsage usage, {required int nowMs}) {
  const day = 86400000;
  const pinned = {'quick', 'jump'};
  int recent(String s, int days) => (usage.uses[s] ?? const []).where((t) => t >= nowMs - days * day).length;
  final hidden = <String>[];
  final rest = <String>[];
  for (final s in available) {
    if (s == 'quick') continue;
    final age = nowMs - (usage.firstSeen[s] ?? nowMs);
    if (!pinned.contains(s) && age >= 21 * day && recent(s, 21) == 0) {
      hidden.add(s);
    } else {
      rest.add(s);
    }
  }
  final index = {for (final (i, s) in available.indexed) s: i};
  rest.sort((a, b) {
    final d = recent(b, 14).compareTo(recent(a, 14));
    return d != 0 ? d : index[a]!.compareTo(index[b]!);
  });
  return (visible: [if (available.contains('quick')) 'quick', ...rest], hidden: hidden);
}
