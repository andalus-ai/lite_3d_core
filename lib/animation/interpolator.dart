/// Abstract base for all animation interpolators.
abstract class Interpolator<T> {
  const Interpolator();

  /// Interpolates between two values at time t (0.0 to 1.0).
  T interpolate(T from, T to, double t);
}
