import 'interpolator.dart';
import 'keyframe.dart';
import 'interpolator/linear_interpolator.dart';

/// Base class for animation tracks.
abstract class AnimationTrack<T> {
  const AnimationTrack({required this.targetPath, required this.keyframes});

  /// Path to the target property (e.g., 'transform.position', 'material.opacity').
  final String targetPath;

  /// List of keyframes defining the animation.
  final List<Keyframe<T>> keyframes;

  /// Gets the interpolated value at a specific time.
  T getValueAtTime(double time) {
    if (keyframes.isEmpty) {
      throw StateError('Cannot evaluate empty track');
    }

    // Handle edge cases
    if (time <= keyframes.first.time) {
      return keyframes.first.value;
    }
    if (time >= keyframes.last.time) {
      return keyframes.last.value;
    }

    // Find the two keyframes to interpolate between
    for (var i = 0; i < keyframes.length - 1; i++) {
      final current = keyframes[i];
      final next = keyframes[i + 1];

      if (time >= current.time && time < next.time) {
        final duration = next.time - current.time;
        final t = duration > 0 ? (time - current.time) / duration : 0.0;
        final interpolator =
            current.interpolator ??
            const LinearInterpolator<num>() as Interpolator<T>;
        return interpolator.interpolate(current.value, next.value, t);
      }
    }

    return keyframes.last.value;
  }

  /// Gets the total duration of this track.
  double get duration {
    if (keyframes.isEmpty) return 0.0;
    return keyframes.last.time - keyframes.first.time;
  }
}
