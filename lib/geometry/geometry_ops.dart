import '../scene/mesh_data.dart';
import '../scene/vec_3d.dart';

/// Geometry operations for mesh manipulation
class GeometryOps {
  /// Merges multiple meshes into one
  static MeshData merge(List<MeshData> meshes) {
    if (meshes.isEmpty) {
      throw ArgumentError('Cannot merge empty list');
    }
    if (meshes.length == 1) return meshes.first;

    final positions = <double>[];
    final normals = <double>[];
    final indices = <int>[];
    var vertexOffset = 0;

    for (final mesh in meshes) {
      positions.addAll(mesh.positions);
      normals.addAll(mesh.normals);

      // Offset indices
      for (final idx in mesh.indices) {
        indices.add(idx + vertexOffset);
      }

      vertexOffset += mesh.vertexCount;
    }

    return MeshData(positions: positions, normals: normals, indices: indices);
  }

  /// Transforms a mesh by a matrix
  static MeshData transform(MeshData mesh, List<List<double>> matrix) {
    final positions = <double>[];
    final normals = <double>[];

    for (var i = 0; i < mesh.vertexCount; i++) {
      final p = Vec3(
        mesh.positions[i * 3],
        mesh.positions[i * 3 + 1],
        mesh.positions[i * 3 + 2],
      );
      final transformed = _transformPoint(p, matrix);
      positions.addAll(transformed.toList());

      final n = Vec3(
        mesh.normals[i * 3],
        mesh.normals[i * 3 + 1],
        mesh.normals[i * 3 + 2],
      );
      final transformedNormal = _transformNormal(n, matrix);
      normals.addAll(transformedNormal.toList());
    }

    return MeshData(
      positions: positions,
      normals: normals,
      indices: mesh.indices,
    );
  }

  static Vec3 _transformPoint(Vec3 p, List<List<double>> m) {
    return Vec3(
      m[0][0] * p.x + m[0][1] * p.y + m[0][2] * p.z + m[0][3],
      m[1][0] * p.x + m[1][1] * p.y + m[1][2] * p.z + m[1][3],
      m[2][0] * p.x + m[2][1] * p.y + m[2][2] * p.z + m[2][3],
    );
  }

  static Vec3 _transformNormal(Vec3 n, List<List<double>> m) {
    // Use inverse transpose for normals
    return Vec3(
      m[0][0] * n.x + m[0][1] * n.y + m[0][2] * n.z,
      m[1][0] * n.x + m[1][1] * n.y + m[1][2] * n.z,
      m[2][0] * n.x + m[2][1] * n.y + m[2][2] * n.z,
    ).normalized();
  }

  /// Computes the bounding box of a mesh
  static (Vec3 min, Vec3 max) boundingBox(MeshData mesh) {
    if (mesh.vertexCount == 0) {
      return (Vec3.zero, Vec3.zero);
    }

    var minX = double.infinity, minY = double.infinity, minZ = double.infinity;
    var maxX = double.negativeInfinity,
        maxY = double.negativeInfinity,
        maxZ = double.negativeInfinity;

    for (var i = 0; i < mesh.positions.length; i += 3) {
      final x = mesh.positions[i];
      final y = mesh.positions[i + 1];
      final z = mesh.positions[i + 2];

      if (x < minX) minX = x;
      if (y < minY) minY = y;
      if (z < minZ) minZ = z;
      if (x > maxX) maxX = x;
      if (y > maxY) maxY = y;
      if (z > maxZ) maxZ = z;
    }

    return (Vec3(minX, minY, minZ), Vec3(maxX, maxY, maxZ));
  }

  /// Computes the center of a mesh
  static Vec3 center(MeshData mesh) {
    final (min, max) = boundingBox(mesh);
    return Vec3((min.x + max.x) / 2, (min.y + max.y) / 2, (min.z + max.z) / 2);
  }
}
