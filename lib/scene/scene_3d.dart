/// Minimal, engine-independent scene graph.
///
/// This mirrors the "Scene / Node / Mesh / Material / Camera / Light"
/// separation described in the Tenun 3D architecture note: charts never
/// know about glTF directly, they only build a [Scene3D]. A separate
/// exporter (see `../gltf/glb_writer.dart`) turns the scene into bytes.
library;

import '../camera/camera_3d.dart';
import '../camera/orbit_camera.dart';
import '../geometry/geometry_ops.dart';
import '../lighting/lighting_config.dart';
import 'environment.dart';
import 'material_3d.dart';
import 'mesh_data.dart';
import 'node_3d.dart';
import 'vec_3d.dart';

/// Everything needed to render one chart as a 3D scene.
/// Generic scene graph - no chart dependencies
class Scene3D {
  const Scene3D({
    required this.nodes,
    this.name = 'scene',
    this.lighting,
    this.camera,
    this.environment,
  });

  final String name;
  final List<Node3D> nodes;
  final LightingConfig? lighting;
  final Camera3D? camera;
  final Environment? environment;

  /// Gets all meshes in the scene
  List<MeshData> get meshes => nodes.map((n) => n.mesh).toList();

  /// Gets all materials in the scene
  List<Material3D> get materials => nodes.map((n) => n.material).toList();

  /// Computes the bounding box of the entire scene
  (Vec3 min, Vec3 max) get boundingBox {
    if (nodes.isEmpty) return (Vec3.zero, Vec3.zero);

    var minX = double.infinity, minY = double.infinity, minZ = double.infinity;
    var maxX = double.negativeInfinity,
        maxY = double.negativeInfinity,
        maxZ = double.negativeInfinity;

    for (final node in nodes) {
      final (min, max) = GeometryOps.boundingBox(node.mesh);
      // Transform by node translation
      final translatedMin = min + node.translation;
      final translatedMax = max + node.translation;

      minX = minX < translatedMin.x ? minX : translatedMin.x;
      minY = minY < translatedMin.y ? minY : translatedMin.y;
      minZ = minZ < translatedMin.z ? minZ : translatedMin.z;
      maxX = maxX > translatedMax.x ? maxX : translatedMax.x;
      maxY = maxY > translatedMax.y ? maxY : translatedMax.y;
      maxZ = maxZ > translatedMax.z ? maxZ : translatedMax.z;
    }

    return (Vec3(minX, minY, minZ), Vec3(maxX, maxY, maxZ));
  }

  /// Creates a scene with default lighting
  factory Scene3D.withDefaultLighting({
    required List<Node3D> nodes,
    String name = 'scene',
  }) {
    return Scene3D(
      nodes: nodes,
      name: name,
      lighting: LightingConfig.defaultSetup(),
      camera: OrbitCamera.defaultPosition(),
    );
  }
}
