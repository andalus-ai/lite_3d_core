import '../scene/vec_3d.dart';
import 'light.dart';

/// Point light - omnidirectional light source at a position.
class PointLight extends Light {
  const PointLight({
    required this.position,
    this.distance = 10.0,
    this.decay = 2.0,
    super.color = const [1.0, 1.0, 1.0],
    super.intensity = 1.0,
    super.name,
    super.castShadow = true,
  });

  /// Position of the light in 3D space.
  final Vec3 position;

  /// Maximum distance the light reaches.
  final double distance;

  /// How quickly the light intensity decays with distance.
  /// 1.0 = linear, 2.0 = quadratic (physically accurate).
  final double decay;
}
