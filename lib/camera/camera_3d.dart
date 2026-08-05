// 3d_core/lib/src/camera/camera_3d.dart
import '../scene/vec_3d.dart';

/// Generic camera - no chart dependencies
abstract class Camera3D {
  const Camera3D();

  /// Gets the camera's position
  Vec3 get position;

  /// Gets the camera's target/look-at
  Vec3 get target;

  /// Gets the camera's up vector
  Vec3 get up;

  /// Gets the field of view (for perspective cameras)
  double get fov;

  /// Gets the near clipping plane
  double get near;

  /// Gets the far clipping plane
  double get far;

  /// Creates a view matrix
  List<List<double>> get viewMatrix;

  /// Creates a projection matrix
  List<List<double>> get projectionMatrix;
}
