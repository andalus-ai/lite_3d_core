import '../interpolator.dart';
import '../keyframe.dart';
import '../animation_track.dart';

/// A track for animating rotation using quaternion interpolation.
///
/// This track manages rotation keyframes and provides smooth quaternion
/// interpolation between keyframe values. It extends [AnimationTrack] with
/// specialized handling for quaternion rotations.
///
/// The track uses quaternions to represent rotations, avoiding gimbal lock
/// issues and providing smooth, continuous rotation animations.
///
/// Example usage:
/// ```dart
/// final track = RotationTrack(
///   targetPath: 'model.joint.rotation',
///   keyframes: [
///     Keyframe(time: 0.0, value: [0.0, 0.0, 0.0, 1.0]), // Identity quaternion
///     Keyframe(time: 1.0, value: [0.0, 0.707, 0.0, 0.707]), // 90° around Y
///   ],
///   interpolator: QuaternionInterpolator(),
/// );
/// ```
///
/// See also:
/// * [AnimationTrack], the base class for animation tracks
/// * [QuaternionInterpolator], for quaternion interpolation strategies
class RotationTrack extends AnimationTrack<List<double>> {
  /// Creates a rotation track with the specified target path and keyframes.
  ///
  /// The [targetPath] must be a valid path to a rotation property that accepts
  /// quaternion values (x, y, z, w components).
  ///
  /// The [keyframes] must contain values that are valid quaternions represented
  /// as [x, y, z, w] lists of 4 doubles. Each quaternion should be normalized
  /// for proper interpolation.
  ///
  /// The optional [interpolator] can be provided to override the default
  /// interpolation strategy for all keyframes. If not specified, a default
  /// quaternion interpolator will be used.
  ///
  /// Throws [ArgumentError] if any keyframe value is not a valid quaternion
  /// (must be exactly 4 elements).
  RotationTrack({
    required super.targetPath,
    required List<Keyframe<List<double>>> keyframes,
    Interpolator<List<double>>? interpolator,
  }) : super(keyframes: _processKeyframes(keyframes, interpolator));

  /// Validates and processes keyframes, ensuring they contain valid quaternions.
  ///
  /// This method validates that all keyframe values are valid quaternions
  /// (lists of 4 doubles) and applies the interpolator to each keyframe.
  ///
  /// Throws [ArgumentError] if validation fails.
  static List<Keyframe<List<double>>> _processKeyframes(
    List<Keyframe<List<double>>> keyframes,
    Interpolator<List<double>>? interpolator,
  ) {
    // Validate each keyframe
    for (final keyframe in keyframes) {
      final value = keyframe.value;
      if (value.length != 4) {
        throw ArgumentError(
          'Rotation keyframe value must be a quaternion represented as '
          'a list of 4 doubles [x, y, z, w], but got ${value.length} elements.',
        );
      }

      // Optional: Validate quaternion normalization (with tolerance)
      final norm = value.fold(0.0, (sum, v) => sum + v * v);
      if (norm < 0.999 || norm > 1.001) {
        throw ArgumentError(
          'Rotation keyframe value must be a normalized quaternion, '
          'but got norm $norm. Expected 1.0 ± 0.001.',
        );
      }
    }

    // Apply interpolator if provided
    if (interpolator != null) {
      return keyframes
          .map(
            (k) => Keyframe(
              time: k.time,
              value: k.value,
              interpolator: interpolator,
            ),
          )
          .toList();
    }

    return keyframes;
  }

  /// Creates a copy of this track with an optional new set of keyframes.
  ///
  /// This is useful for creating modified versions of the track while
  /// preserving the target path and other properties.
  RotationTrack copyWith({
    String? targetPath,
    List<Keyframe<List<double>>>? keyframes,
    Interpolator<List<double>>? interpolator,
  }) {
    return RotationTrack(
      targetPath: targetPath ?? this.targetPath,
      keyframes: keyframes ?? this.keyframes,
      interpolator: interpolator,
    );
  }

  /// Returns a string representation of this rotation track for debugging.
  @override
  String toString() {
    return 'RotationTrack(targetPath: $targetPath, keyframes: ${keyframes.length})';
  }
}
