import '../../scene/vec_3d.dart';
import '../interpolator.dart';
import '../keyframe.dart';
import '../animation_track.dart';

/// Track for animating material properties (e.g., opacity, roughness, metalness).
///
/// This track handles scalar material property animations with double values.
/// Common use cases include opacity fading, roughness changes, and metalness
/// transitions.
///
/// Example:
/// ```dart
/// final opacityTrack = MaterialTrack(
///   targetPath: 'material.opacity',
///   keyframes: [
///     Keyframe(time: 0.0, value: 1.0),
///     Keyframe(time: 1.0, value: 0.0),
///   ],
///   interpolator: AnimationCurves.easeInOut,
/// );
/// ```
class MaterialTrack extends AnimationTrack<double> {
  MaterialTrack({
    required super.targetPath,
    required List<Keyframe<double>> keyframes,
    Interpolator<double>? interpolator,
  }) : super(keyframes: _processKeyframes(keyframes, interpolator));

  /// Validates and processes material property keyframes.
  ///
  /// Ensures values are within valid ranges for common material properties.
  static List<Keyframe<double>> _processKeyframes(
    List<Keyframe<double>> keyframes,
    Interpolator<double>? interpolator,
  ) {
    // Validate each keyframe
    for (final keyframe in keyframes) {
      final value = keyframe.value;
      // Most material properties are in [0, 1] range
      if (value < 0 || value > 1) {
        // Warning only, not an error - some properties like roughness can be > 1
        // But we'll still validate for common cases
        if (value < -1 || value > 2) {
          throw ArgumentError(
            'Material property value should typically be in [0, 1] range, '
            'but got $value. If this is intentional, consider using a custom track.',
          );
        }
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
  MaterialTrack copyWith({
    String? targetPath,
    List<Keyframe<double>>? keyframes,
    Interpolator<double>? interpolator,
  }) {
    return MaterialTrack(
      targetPath: targetPath ?? this.targetPath,
      keyframes: keyframes ?? this.keyframes,
      interpolator: interpolator,
    );
  }

  @override
  String toString() {
    return 'MaterialTrack(targetPath: $targetPath, keyframes: ${keyframes.length})';
  }
}
