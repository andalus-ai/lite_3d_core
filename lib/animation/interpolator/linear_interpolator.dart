import '../interpolator.dart';

/// Linear interpolation for numeric values.
class LinearInterpolator<T extends num> extends Interpolator<T> {
  const LinearInterpolator();

  @override
  T interpolate(T from, T to, double t) {
    if (from is double && to is double) {
      return (from + (to - from) * t) as T;
    } else if (from is int && to is int) {
      return ((from + (to - from) * t).round()) as T;
    }
    return from;
  }
}
