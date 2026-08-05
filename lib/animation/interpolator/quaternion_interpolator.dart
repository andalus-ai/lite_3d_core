import 'dart:math' as math;

import '../interpolator.dart';

/// A specialized interpolator for quaternion values using spherical linear
/// interpolation (SLERP).
///
/// This interpolator provides smooth, constant angular velocity interpolation
/// between two quaternions, avoiding the issues of linear interpolation on
/// quaternions.
class QuaternionInterpolator implements Interpolator<List<double>> {
  /// Creates a quaternion interpolator with optional shortest path handling.
  const QuaternionInterpolator({
    this.shortestPath = true,
    this.normalizeResult = true,
    this.tolerance = 1e-6,
  });

  /// Whether to use the shortest path for interpolation.
  ///
  /// When true, ensures the interpolation takes the shortest angular path
  /// between two quaternions. This is usually desired for smooth rotations.
  final bool shortestPath;

  /// Whether to normalize the result to unit length.
  ///
  /// Useful for ensuring numerical stability over many interpolations.
  final bool normalizeResult;

  /// Tolerance for quaternion validation and normalization.
  final double tolerance;

  @override
  List<double> interpolate(List<double> from, List<double> to, double t) {
    if (t <= 0) return from;
    if (t >= 1) return to;

    // Validate quaternions
    _validateQuaternion(from);
    _validateQuaternion(to);

    // Work with mutable copies
    var fromVec = List<double>.from(from);
    var toVec = List<double>.from(to);

    // Normalize inputs (handle denormalized quaternions gracefully)
    fromVec = _normalize(fromVec);
    toVec = _normalize(toVec);

    // SLERP implementation
    double dot = _dotProduct(fromVec, toVec);

    // Ensure shortest path
    if (shortestPath && dot < 0) {
      dot = -dot;
      toVec = toVec.map((v) => -v).toList();
    }

    // Clamp dot to avoid numerical issues
    dot = dot.clamp(-1.0, 1.0);

    // If very close, use linear interpolation (avoid division by zero)
    if (dot > 0.9995) {
      final result = [
        fromVec[0] + (toVec[0] - fromVec[0]) * t,
        fromVec[1] + (toVec[1] - fromVec[1]) * t,
        fromVec[2] + (toVec[2] - fromVec[2]) * t,
        fromVec[3] + (toVec[3] - fromVec[3]) * t,
      ];
      return normalizeResult ? _normalize(result) : result;
    }

    // SLERP with trigonometric functions
    final theta = math.acos(dot);
    final sinTheta = math.sin(theta);
    final scaleA = math.sin((1 - t) * theta) / sinTheta;
    final scaleB = math.sin(t * theta) / sinTheta;

    final result = [
      fromVec[0] * scaleA + toVec[0] * scaleB,
      fromVec[1] * scaleA + toVec[1] * scaleB,
      fromVec[2] * scaleA + toVec[2] * scaleB,
      fromVec[3] * scaleA + toVec[3] * scaleB,
    ];

    return normalizeResult ? _normalize(result) : result;
  }

  /// Validates that a quaternion has exactly 4 components.
  void _validateQuaternion(List<double> q) {
    if (q.length != 4) {
      throw ArgumentError(
        'Quaternion must have exactly 4 components [x, y, z, w], '
        'but got ${q.length}',
      );
    }
  }

  /// Normalizes a quaternion to unit length.
  List<double> _normalize(List<double> q) {
    final norm = math.sqrt(
      q[0] * q[0] + q[1] * q[1] + q[2] * q[2] + q[3] * q[3],
    );
    if (norm < tolerance) {
      // Return identity quaternion for near-zero norm
      return [0.0, 0.0, 0.0, 1.0];
    }
    return [q[0] / norm, q[1] / norm, q[2] / norm, q[3] / norm];
  }

  /// Computes the dot product of two quaternions.
  double _dotProduct(List<double> a, List<double> b) {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2] + a[3] * b[3];
  }
}
