import '../scene/vec_3d.dart';
import 'light.dart';

/// Spot light - directional light with a cone shape.
class SpotLight extends Light {
  const SpotLight({
    required this.position,
    required this.direction,
    this.angle = 0.785, // 45 degrees in radians
    this.penumbra = 0.0,
    this.distance = 10.0,
    this.decay = 2.0,
    super.color = const [1.0, 1.0, 1.0],
    super.intensity = 1.0,
    super.name,
    super.castShadow = true,
  });

  /// Position of the light.
  final Vec3 position;

  /// Direction the spot is pointing.
  final Vec3 direction;

  /// Maximum angle of the light cone in radians.
  final double angle;

  /// Percent of the light cone where there is a smooth falloff (0.0 to 1.0).
  final double penumbra;

  /// Maximum distance the light reaches.
  final double distance;

  /// How quickly the light intensity decays with distance.
  final double decay;
}
