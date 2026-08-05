import 'interpolator.dart';

/// Transition between states
class Transition {
  const Transition({
    this.target,
    this.condition,
    this.duration = 0.3,
    this.interpolator,
  });

  final String? target;
  final bool Function()? condition;
  final double duration;
  final Interpolator? interpolator;
}
