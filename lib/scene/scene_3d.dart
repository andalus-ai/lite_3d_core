/// Minimal, engine-independent scene graph.
///
/// This mirrors the "Scene / Node / Mesh / Material / Camera / Light"
/// separation described in the Tenun 3D architecture note: charts never
/// know about glTF directly, they only build a [Scene3D]. A separate
/// exporter (see `../gltf/glb_writer.dart`) turns the scene into bytes.
library;

import 'node_3d.dart';

/// Everything needed to render one chart as a 3D scene.
class Scene3D {
  const Scene3D({required this.nodes, this.name = 'tenun_3d_scene'});

  final String name;
  final List<Node3D> nodes;
}
