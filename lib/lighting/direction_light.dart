import '../scene/vec_3d.dart';
import 'light.dart';

/// Directional light - simulates distant light source like the sun.
/// All rays are parallel.
class DirectionalLight extends Light {
  const DirectionalLight({
    required this.direction,
    super.color = const [1.0, 1.0, 1.0],
    super.intensity = 1.0,
    super.name,
    super.castShadow = true,
  });

  /// Direction the light is pointing (normalized vector).
  final Vec3 direction;
}
