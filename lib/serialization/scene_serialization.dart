import 'dart:convert';
import '../scene/scene_3d.dart';
import '../scene/node_3d.dart';
import '../scene/material_3d.dart';
import '../scene/mesh_data.dart';
import '../scene/vec_3d.dart';

/// Scene serialization for saving/loading
class SceneSerializer {
  /// Serializes a scene to JSON
  static String serialize(Scene3D scene) {
    final json = {
      'name': scene.name,
      'nodes': scene.nodes.map((node) => _serializeNode(node)).toList(),
      'version': '1.0',
      'timestamp': DateTime.now().toIso8601String(),
    };
    return jsonEncode(json);
  }

  /// Deserializes a scene from JSON
  static Scene3D deserialize(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final nodes = (json['nodes'] as List)
        .map((n) => _deserializeNode(n))
        .toList();
    return Scene3D(nodes: nodes, name: json['name'] as String);
  }

  static Map<String, dynamic> _serializeNode(Node3D node) {
    return {
      'name': node.name,
      'translation': [
        node.translation.x,
        node.translation.y,
        node.translation.z,
      ],
      'rotation': node.rotation,
      'material': _serializeMaterial(node.material),
      'mesh': _serializeMesh(node.mesh),
      'datumId': node.datumId,
      'seriesId': node.seriesId,
      'animatable': node.animatable,
    };
  }

  static Node3D _deserializeNode(Map<String, dynamic> json) {
    return Node3D(
      name: json['name'] as String,
      mesh: _deserializeMesh(json['mesh'] as Map<String, dynamic>),
      material: _deserializeMaterial(json['material'] as Map<String, dynamic>),
      translation: Vec3(
        json['translation'][0] as double,
        json['translation'][1] as double,
        json['translation'][2] as double,
      ),
      rotation: (json['rotation'] as List?)?.map((e) => e as double).toList(),
      datumId: json['datumId'] as String?,
      seriesId: json['seriesId'] as String?,
      animatable: json['animatable'] as bool? ?? true,
    );
  }

  static Map<String, dynamic> _serializeMesh(MeshData mesh) {
    return {
      'positions': mesh.positions,
      'normals': mesh.normals,
      'indices': mesh.indices,
    };
  }

  static MeshData _deserializeMesh(Map<String, dynamic> json) {
    return MeshData(
      positions: (json['positions'] as List).map((e) => e as double).toList(),
      normals: (json['normals'] as List).map((e) => e as double).toList(),
      indices: (json['indices'] as List).map((e) => e as int).toList(),
    );
  }

  static Map<String, dynamic> _serializeMaterial(Material3D material) {
    return {
      'baseColor': material.baseColor,
      'metallic': material.metallic,
      'roughness': material.roughness,
      'opacity': material.opacity,
      'name': material.name,
    };
  }

  static Material3D _deserializeMaterial(Map<String, dynamic> json) {
    return Material3D(
      baseColor: (json['baseColor'] as List).map((e) => e as double).toList(),
      metallic: json['metallic'] as double,
      roughness: json['roughness'] as double,
      opacity: json['opacity'] as double,
      name: json['name'] as String?,
    );
  }
}
