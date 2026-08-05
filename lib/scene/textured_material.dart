import 'material_3d.dart';
import 'texture.dart';

/// PBR Material with texture support
class TexturedMaterial3D extends Material3D {
  const TexturedMaterial3D({
    required super.baseColor,
    super.metallic = 0.1,
    super.roughness = 0.6,
    super.opacity = 1.0,
    super.name,
    this.baseColorTexture,
    this.metallicRoughnessTexture,
    this.normalTexture,
    this.emissiveTexture,
    this.occlusionTexture,
    this.emissiveFactor = const [0, 0, 0],
    this.alphaMode = AlphaMode.opaque,
    this.doubleSided = false,
  });

  final Texture3D? baseColorTexture;
  final Texture3D? metallicRoughnessTexture;
  final Texture3D? normalTexture;
  final Texture3D? emissiveTexture;
  final Texture3D? occlusionTexture;
  final List<double> emissiveFactor;
  final AlphaMode alphaMode;
  final bool doubleSided;
}

enum AlphaMode { opaque, blend, mask }
