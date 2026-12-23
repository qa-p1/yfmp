import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../engine/models.dart';

/// Starts getting a song ready the moment the user reaches for it: press
/// down on touch, or rest the pointer on it for a moment on desktop. The
/// tap that follows then plays from bytes already here (ANM's `prepare`,
/// OpenTune's touch-down prefetch).
class PlayIntent extends ConsumerStatefulWidget {
  const PlayIntent({required this.track, required this.child, super.key});
  final Track? track;
  final Widget child;

  @override
  ConsumerState<PlayIntent> createState() => _PlayIntentState();
}

class _PlayIntentState extends ConsumerState<PlayIntent> {
  static final _recent = <String, DateTime>{};
  Timer? _hover;

  void _fire() {
    final t = widget.track;
    if (t == null || t.isLocal) return;
    final now = DateTime.now();
    final last = _recent[t.id];
    if (last != null && now.difference(last) < const Duration(minutes: 2)) return;
    _recent[t.id] = now;
    if (_recent.length > 200) _recent.remove(_recent.keys.first);
    unawaited(ref.read(servicesProvider).streams.intent(t));
  }

  @override
  void dispose() {
    _hover?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _fire(),
    child: MouseRegion(
      onEnter: (_) {
        _hover?.cancel();
        _hover = Timer(const Duration(milliseconds: 150), _fire);
      },
      onExit: (_) => _hover?.cancel(),
      child: widget.child,
    ),
  );
}
