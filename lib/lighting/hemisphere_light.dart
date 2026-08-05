import '../scene/vec_3d.dart';
import 'light.dart';

/// Hemisphere light - sky and ground color blend based on direction.
class HemisphereLight extends Light {
  const HemisphereLight({
    required this.skyColor,
    required this.groundColor,
    this.direction = const Vec3(0, 1, 0),
    super.intensity = 1.0,
    super.name,
    required super.color,
  });

  /// Color of the sky (top hemisphere).
  final List<double> skyColor;

  /// Color of the ground (bottom hemisphere).
  final List<double> groundColor;

  /// Direction defining the up axis for the hemisphere.
  final Vec3 direction;
}
