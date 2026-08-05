import 'texture.dart';

/// Skybox representation
class Skybox {
  const Skybox({
    required this.type,
    this.color,
    this.texture,
    this.top,
    this.bottom,
    this.left,
    this.right,
    this.front,
    this.back,
    this.exposure = 1.0,
    this.rotation = const [0, 0, 0, 1],
  });

  final SkyboxType type;
  final List<double>? color;
  final Texture3D? texture;
  final List<double>? top;
  final List<double>? bottom;
  final List<double>? left;
  final List<double>? right;
  final List<double>? front;
  final List<double>? back;
  final double exposure;
  final List<double> rotation;

  /// Creates a solid color skybox
  factory Skybox.color(List<double> color) {
    return Skybox(type: SkyboxType.color, color: color);
  }

  /// Creates a gradient skybox
  factory Skybox.gradient({
    required List<double> top,
    required List<double> bottom,
  }) {
    return Skybox(type: SkyboxType.gradient, top: top, bottom: bottom);
  }

  /// Creates a texture skybox
  factory Skybox.texture(Texture3D texture) {
    return Skybox(type: SkyboxType.texture, texture: texture);
  }

  /// Creates a cubemap skybox
  factory Skybox.cubemap({
    required List<double> top,
    required List<double> bottom,
    required List<double> left,
    required List<double> right,
    required List<double> front,
    required List<double> back,
  }) {
    return Skybox(
      type: SkyboxType.cubemap,
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      front: front,
      back: back,
    );
  }
}

enum SkyboxType { color, gradient, texture, cubemap }
