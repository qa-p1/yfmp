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
