import 'interpolator/bezier_interpolator.dart';
import 'interpolator/linear_interpolator.dart';

/// Pre-built animation curves for common effects.
class AnimationCurves {
  static const LinearInterpolator<double> linear = LinearInterpolator();
  static const BezierInterpolator easeIn = BezierInterpolator(
    cp1: 0.42,
    cp2: 0.0,
  );
  static const BezierInterpolator easeOut = BezierInterpolator(
    cp1: 0.0,
    cp2: 0.58,
  );
  static const BezierInterpolator easeInOut = BezierInterpolator(
    cp1: 0.42,
    cp2: 0.58,
  );
  static const BezierInterpolator easeInBack = BezierInterpolator(
    cp1: 0.6,
    cp2: -0.2,
  );
  static const BezierInterpolator easeOutBack = BezierInterpolator(
    cp1: 0.4,
    cp2: 1.4,
  );
}
