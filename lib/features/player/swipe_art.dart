import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/design/springs.dart';
import '../../core/design/theme.dart';

/// Artwork you can drag sideways to skip. It follows your finger, flies off
/// when the swipe commits, and the new cover springs in from the other side.
/// A short drag springs back.
class SwipeArt extends StatefulWidget {
  const SwipeArt({required this.trackKey, required this.child, required this.onNext, required this.onPrevious, super.key});

  /// Changes when the song changes, so the new cover can arrive.
  final Object? trackKey;
  final Widget child;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  State<SwipeArt> createState() => _SwipeArtState();
}

class _SwipeArtState extends State<SwipeArt> with SingleTickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(vsync: this);
  double _width = 300;
  int _pending = 0; // -1 previous, 1 next: the side the new cover comes from.
  Timer? _comeBack;

  @override
  void didUpdateWidget(SwipeArt old) {
    super.didUpdateWidget(old);
    if (old.trackKey != widget.trackKey && _pending != 0) {
      _comeBack?.cancel();
      // New cover enters from the side opposite the swipe.
      _x.value = _pending * _width * 0.55;
      _pending = 0;
      unawaited(_x.springTo(0, spring: YSprings.lively, reduceMotion: context.reduceMotion));
    }
  }

  @override
  void dispose() {
    _comeBack?.cancel();
    _x.dispose();
    super.dispose();
  }

  Future<void> _end(DragEndDetails d) async {
    final v = d.primaryVelocity ?? 0;
    final commit = _x.value.abs() > _width * 0.28 || v.abs() > 650;
    final dir = commit ? (v.abs() > 650 ? -v.sign : -_x.value.sign).toInt() : 0;
    if (dir == 0) {
      await _x.springTo(0, spring: YSprings.snappy, velocity: v, reduceMotion: context.reduceMotion);
      return;
    }
    _pending = dir;
    final reduce = context.reduceMotion;
    await _x.springTo(-dir * _width * 1.1, spring: YSprings.smooth, velocity: v, reduceMotion: reduce);
    if (!mounted) return;
    if (dir > 0) {
      widget.onNext();
    } else {
      widget.onPrevious();
    }
    // If the song doesn't change (end of queue), come back.
    _comeBack?.cancel();
    _comeBack = Timer(const Duration(milliseconds: 400), () {
      if (mounted && _pending != 0) {
        _pending = 0;
        unawaited(_x.springTo(0, spring: YSprings.snappy, reduceMotion: reduce));
      }
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _width = box.maxWidth.isFinite ? box.maxWidth : 300;
      return GestureDetector(
        onHorizontalDragStart: (_) => _x.stop(),
        onHorizontalDragUpdate: (d) => _x.value += d.delta.dx,
        onHorizontalDragEnd: _end,
        child: AnimatedBuilder(
          animation: _x,
          builder: (_, child) {
            final f = (_x.value / _width).clamp(-1.0, 1.0);
            return Transform.translate(
              offset: Offset(_x.value, 0),
              child: Transform.rotate(
                angle: f * 0.06,
                child: Opacity(opacity: (1 - f.abs() * 0.6).clamp(0.0, 1.0), child: child),
              ),
            );
          },
          child: widget.child,
        ),
      );
    },
  );
}
