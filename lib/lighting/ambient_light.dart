import 'light.dart';

/// Ambient light - uniform illumination from all directions.
class AmbientLight extends Light {
  const AmbientLight({
    super.color = const [1.0, 1.0, 1.0],
    super.intensity = 1.0,
    super.name,
  });
}
