/// A PBR-ish material. `flutter_3d_controller` renders through
/// google's `model-viewer`, which understands glTF's
/// metallic/roughness material model, so we expose exactly that
/// rather than inventing our own shading model.
class Material3D {
  const Material3D({
    required this.baseColor,
    this.metallic = 0.1,
    this.roughness = 0.6,
    this.opacity = 1.0,
    this.doubleSided = false,
    this.name,
  });

  /// RGBA in 0..1.
  final List<double> baseColor;
  final double metallic;
  final double roughness;
  final double opacity;
  final String? name;
  final dynamic doubleSided;
}
