import '../camera/orbit_camera.dart';
import '../lighting/lighting_config.dart';
import 'material_3d.dart';
import 'node_3d.dart';
import 'scene_3d.dart';
import 'vec_3d.dart';

/// Anatomy scene adapter for [lite_3d_core].
/// Bridges human anatomy hierarchy and anatomical models into the core [Scene3D] graph.
class AnatomySceneAdapter {
  /// Builds a [Scene3D] representation for an anatomical system
  static Scene3D buildSystemScene({
    required String systemName,
    required String latinName,
    required List<AnatomyNodeDefinition> parts,
    OrbitCamera? camera,
    LightingConfig? lighting,
  }) {
    final nodes = <Node3D>[];

    for (final part in parts) {
      final node = Node3D(
        name: part.id,
        translation: part.position,
        scale: part.scale,
        material: Material3D(
          name: '${part.id}_material',
          baseColorHex: part.colorHex,
          roughness: 0.45,
          metallic: 0.1,
        ),
      );
      nodes.add(node);
    }

    return Scene3D(
      name: systemName,
      nodes: nodes,
      camera: camera ?? OrbitCamera.defaultPosition(),
      lighting: lighting ?? LightingConfig.defaultSetup(),
    );
  }
}

class AnatomyNodeDefinition {
  final String id;
  final String name;
  final String latin;
  final String colorHex;
  final Vec3D position;
  final Vec3D scale;

  const AnatomyNodeDefinition({
    required this.id,
    required this.name,
    required this.latin,
    required this.colorHex,
    this.position = const Vec3D(0, 0, 0),
    this.scale = const Vec3D(1, 1, 1),
  });
}
