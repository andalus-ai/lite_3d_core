import '../interpolator.dart';
import '../interpolator/step_interpolator.dart';
import '../keyframe.dart';
import '../animation_track.dart';

/// Track for animating visibility/boolean properties.
///
/// This track handles discrete visibility changes using boolean values.
/// It automatically uses step interpolation to ensure crisp transitions
/// between visible and hidden states.
///
/// Example:
/// ```dart
/// final visibilityTrack = VisibilityTrack(
///   targetPath: 'node.visible',
///   keyframes: [
///     Keyframe(time: 0.0, value: true),
///     Keyframe(time: 1.0, value: false),
///     Keyframe(time: 2.0, value: true),
///   ],
/// );
/// ```
class VisibilityTrack extends AnimationTrack<bool> {
  VisibilityTrack({
    required super.targetPath,
    required List<Keyframe<bool>> keyframes,
    Interpolator<bool>? interpolator,
  }) : super(keyframes: _processKeyframes(keyframes, interpolator));

  /// Validates and processes visibility keyframes.
  ///
  /// Ensures the interpolator is appropriate for boolean values and
  /// applies step interpolation by default if none is provided.
  static List<Keyframe<bool>> _processKeyframes(
    List<Keyframe<bool>> keyframes,
    Interpolator<bool>? interpolator,
  ) {
    // Default to step interpolator for boolean values
    final effectiveInterpolator =
        interpolator ?? const StepInterpolator<bool>();

    return keyframes
        .map(
          (k) => Keyframe(
            time: k.time,
            value: k.value,
            interpolator: effectiveInterpolator,
          ),
        )
        .toList();
  }

  /// Creates a copy of this track with optional new parameters.
  VisibilityTrack copyWith({
    String? targetPath,
    List<Keyframe<bool>>? keyframes,
    Interpolator<bool>? interpolator,
  }) {
    return VisibilityTrack(
      targetPath: targetPath ?? this.targetPath,
      keyframes: keyframes ?? this.keyframes,
      interpolator: interpolator,
    );
  }

  @override
  String toString() {
    return 'VisibilityTrack(targetPath: $targetPath, keyframes: ${keyframes.length})';
  }
}
