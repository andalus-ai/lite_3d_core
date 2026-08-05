import '../interpolator.dart';

/// Step interpolation for discrete value changes.
class StepInterpolator<T> extends Interpolator<T> {
  const StepInterpolator();

  @override
  T interpolate(T from, T to, double t) {
    return t < 1.0 ? from : to;
  }
}
