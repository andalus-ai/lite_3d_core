/// Animation system for tenun_3d_core.
///
/// Provides a complete animation framework with timelines, tracks,
/// keyframes, interpolators, and players - matching modern rendering
/// engine architecture.
library;

import 'interpolator.dart';

/// A single keyframe in an animation track.
class Keyframe<T> {
  const Keyframe({required this.time, required this.value, this.interpolator});

  /// Time in seconds when this keyframe occurs.
  final double time;

  /// The value at this keyframe.
  final T value;

  /// Optional custom interpolator for this keyframe.
  final Interpolator<T>? interpolator;
}

/// Simple function type for callbacks without parameters.
typedef VoidCallback = void Function();
