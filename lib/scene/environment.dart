import 'fog.dart';
import 'skybox.dart';

/// Environment configuration
class Environment {
  const Environment({
    required this.skybox,
    this.ambientColor = const [0.1, 0.1, 0.1],
    this.ambientIntensity = 1.0,
    this.exposure = 1.0,
    this.fog,
    this.groundColor,
  });

  final Skybox skybox;
  final List<double> ambientColor;
  final double ambientIntensity;
  final double exposure;
  final Fog? fog;
  final List<double>? groundColor;

  /// Creates a default environment
  factory Environment.defaultEnvironment() {
    return Environment(
      skybox: Skybox.gradient(
        top: const [0.4, 0.6, 0.9],
        bottom: const [0.8, 0.9, 1.0],
      ),
      ambientColor: const [0.2, 0.2, 0.2],
      ambientIntensity: 0.5,
    );
  }
}
