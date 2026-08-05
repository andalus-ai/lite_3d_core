import '../interpolator.dart';

/// Bezier curve interpolation for smooth animations.
class BezierInterpolator extends Interpolator<double> {
  const BezierInterpolator({this.cp1 = 0.25, this.cp2 = 0.75});

  final double cp1; // Control point 1
  final double cp2; // Control point 2

  @override
  double interpolate(double from, double to, double t) {
    final eased = _cubicBezier(t, cp1, cp2);
    return from + (to - from) * eased;
  }

  double _cubicBezier(double t, double p1, double p2) {
    final u = 1.0 - t;
    return 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t;
  }
}
