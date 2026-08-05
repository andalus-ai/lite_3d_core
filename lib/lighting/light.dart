/// Lighting system for 3D scenes.
///
/// Provides abstract lighting types matching modern rendering engines:
/// Ambient, Directional, Point, Spot, Hemisphere, and HDRI.
library;

/// Base class for all light types.
abstract class Light {
  const Light({
    required this.color,
    required this.intensity,
    this.name,
    this.castShadow = false,
  });

  /// RGB color [r, g, b] in 0..1 range.
  final List<double> color;

  /// Light intensity (brightness multiplier).
  final double intensity;

  /// Optional name for identification.
  final String? name;

  /// Whether this light casts shadows.
  final bool castShadow;
}
