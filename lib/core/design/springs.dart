import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Spring presets (spec 02 §7). Gestures hand their release velocity to a
/// spring, so motion continues from the finger instead of restarting.
abstract final class YSprings {
  /// Settling back after a drag that didn't commit: quick, no overshoot.
  static final SpringDescription snappy = SpringDescription.withDampingRatio(mass: 1, stiffness: 520, ratio: 1);

  /// Things that travel far, like the player leaving the screen.
  static final SpringDescription smooth = SpringDescription.withDampingRatio(mass: 1, stiffness: 300, ratio: 0.95);

  /// Small confirmations, like artwork landing after a skip: a hint of bounce.
  static final SpringDescription lively = SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 0.72);
}

extension SpringTo on AnimationController {
  /// Animates to [target] with [spring], starting at the gesture's
  /// [velocity] (units per second of this controller's value).
  TickerFuture springTo(double target, {required SpringDescription spring, double velocity = 0, bool reduceMotion = false}) {
    if (reduceMotion) {
      value = target;
      return TickerFuture.complete();
    }
    return animateWith(SpringSimulation(spring, value, target, velocity));
  }
}

/// Curves for implicit animations that should feel like springs.
abstract final class YCurves {
  /// The new design's overshoot curve, cubic-bezier(.32, 1.28, .42, 1):
  /// tab pill, mini player arrival, lyric lines settling.
  static const Curve spring = Cubic(0.32, 1.28, 0.42, 1);

  /// Smooth deceleration with no overshoot, cubic-bezier(.22, 1, .36, 1).
  static const Curve glide = Cubic(0.22, 1, 0.36, 1);
}
