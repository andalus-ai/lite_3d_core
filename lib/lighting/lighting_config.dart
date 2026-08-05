import '../scene/vec_3d.dart';
import 'ambient_light.dart';
import 'direction_light.dart';
import 'hdri_lght.dart';
import 'hemisphere_light.dart';
import 'point_light.dart';
import 'spot_light.dart';

/// Lighting configuration for a scene.
class LightingConfig {
  const LightingConfig({
    this.ambientLight,
    this.directionalLights = const [],
    this.pointLights = const [],
    this.spotLights = const [],
    this.hemisphereLight,
    this.hdriLight,
    this.shadowsEnabled = true,
  });

  /// Ambient light component.
  final AmbientLight? ambientLight;

  /// List of directional lights.
  final List<DirectionalLight> directionalLights;

  /// List of point lights.
  final List<PointLight> pointLights;

  /// List of spot lights.
  final List<SpotLight> spotLights;

  /// Hemisphere light (only one allowed).
  final HemisphereLight? hemisphereLight;

  /// HDRI environment light (only one allowed).
  final HDRILight? hdriLight;

  /// Whether shadows are enabled globally.
  final bool shadowsEnabled;

  /// Creates a default lighting setup with ambient + one directional light.
  factory LightingConfig.defaultSetup() {
    return LightingConfig(
      ambientLight: const AmbientLight(color: [0.4, 0.4, 0.4], intensity: 1.0),
      directionalLights: [
        const DirectionalLight(
          direction: Vec3(-1, -1, -1),
          color: [1.0, 1.0, 1.0],
          intensity: 1.0,
          castShadow: true,
        ),
      ],
      shadowsEnabled: true,
    );
  }

  /// Creates a studio lighting setup (three-point lighting).
  factory LightingConfig.studio() {
    return LightingConfig(
      ambientLight: const AmbientLight(color: [0.2, 0.2, 0.2], intensity: 0.5),
      directionalLights: [
        // Key light
        const DirectionalLight(
          direction: Vec3(-1, -1, -0.5),
          color: [1.0, 1.0, 1.0],
          intensity: 1.0,
          castShadow: true,
        ),
        // Fill light
        const DirectionalLight(
          direction: Vec3(1, -0.5, -0.5),
          color: [0.8, 0.9, 1.0],
          intensity: 0.5,
          castShadow: false,
        ),
        // Rim light
        const DirectionalLight(
          direction: Vec3(0, -0.5, 1),
          color: [1.0, 1.0, 1.0],
          intensity: 0.3,
          castShadow: false,
        ),
      ],
      shadowsEnabled: true,
    );
  }

  /// Creates a flat lighting setup (minimal shadows).
  factory LightingConfig.flat() {
    return LightingConfig(
      ambientLight: const AmbientLight(color: [0.6, 0.6, 0.6], intensity: 1.0),
      directionalLights: [
        const DirectionalLight(
          direction: Vec3(0, -1, 0),
          color: [1.0, 1.0, 1.0],
          intensity: 0.5,
          castShadow: false,
        ),
      ],
      shadowsEnabled: false,
    );
  }

  /// Creates a dramatic lighting setup (high contrast).
  factory LightingConfig.dramatic() {
    return LightingConfig(
      ambientLight: const AmbientLight(color: [0.1, 0.1, 0.1], intensity: 0.3),
      directionalLights: [
        const DirectionalLight(
          direction: Vec3(-0.5, -1, -0.5),
          color: [1.0, 0.95, 0.9],
          intensity: 1.5,
          castShadow: true,
        ),
      ],
      spotLights: [
        const SpotLight(
          position: Vec3(2, 3, 2),
          direction: Vec3(-1, -1, -1),
          angle: 0.5,
          penumbra: 0.3,
          color: [1.0, 0.8, 0.6],
          intensity: 2.0,
          castShadow: true,
        ),
      ],
      shadowsEnabled: true,
    );
  }

  /// Gets total number of lights.
  int get totalLights =>
      (ambientLight != null ? 1 : 0) +
      directionalLights.length +
      pointLights.length +
      spotLights.length +
      (hemisphereLight != null ? 1 : 0) +
      (hdriLight != null ? 1 : 0);

  /// Gets whether any light casts shadows.
  bool get hasShadowCasters =>
      shadowsEnabled &&
      (directionalLights.any((l) => l.castShadow) ||
          pointLights.any((l) => l.castShadow) ||
          spotLights.any((l) => l.castShadow));
}
