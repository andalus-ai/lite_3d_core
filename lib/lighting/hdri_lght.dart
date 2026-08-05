import 'light.dart';

/// HDRI environment light - image-based lighting.
class HDRILight extends Light {
  const HDRILight({
    required this.environmentMap,
    super.intensity = 1.0,
    super.name,
    this.rotation = const [0, 0, 0, 1],
  }) : super(color: const [1.0, 1.0, 1.0]);

  /// Path or data for the HDRI environment map.
  final String environmentMap;

  /// Rotation quaternion for the environment map.
  final List<double> rotation;
}
