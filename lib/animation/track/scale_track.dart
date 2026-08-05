import '../../scene/vec_3d.dart';
import '../interpolator.dart';
import '../keyframe.dart';
import '../animation_track.dart';

/// Track for animating 3D scale/transform properties.
///
/// This track handles scale animations using [Vec3] values for
/// x, y, and z scale components.
///
/// Example:
/// ```dart
/// final scaleTrack = ScaleTrack(
///   targetPath: 'model.transform.scale',
///   keyframes: [
///     Keyframe(time: 0.0, value: Vec3(1, 1, 1)),
///     Keyframe(time: 1.0, value: Vec3(2, 2, 2)),
///   ],
/// );
/// ```
class ScaleTrack extends AnimationTrack<Vec3> {
  ScaleTrack({
    required super.targetPath,
    required List<Keyframe<Vec3>> keyframes,
    Interpolator<Vec3>? interpolator,
  }) : super(keyframes: _processKeyframes(keyframes, interpolator));

  /// Validates and processes scale keyframes.
  ///
  /// Ensures all values are positive (scale components should typically be > 0)
  /// and applies the interpolator if provided.
  static List<Keyframe<Vec3>> _processKeyframes(
    List<Keyframe<Vec3>> keyframes,
    Interpolator<Vec3>? interpolator,
  ) {
    // Validate each keyframe
    for (final keyframe in keyframes) {
      final value = keyframe.value;
      // Validate that scale is positive (common constraint)
      if (value.x < 0 || value.y < 0 || value.z < 0) {
        throw ArgumentError(
          'Scale values should be non-negative, but got (${value.x}, ${value.y}, ${value.z})',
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

  /// Creates a copy of this track with optional new parameters.
  ScaleTrack copyWith({
    String? targetPath,
    List<Keyframe<Vec3>>? keyframes,
    Interpolator<Vec3>? interpolator,
  }) {
    return ScaleTrack(
      targetPath: targetPath ?? this.targetPath,
      keyframes: keyframes ?? this.keyframes,
      interpolator: interpolator,
    );
  }

  @override
  String toString() {
    return 'ScaleTrack(targetPath: $targetPath, keyframes: ${keyframes.length})';
  }
}
