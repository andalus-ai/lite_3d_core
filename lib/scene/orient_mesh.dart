import 'mesh_data.dart';
import 'vec_3d.dart';

/// A mesh generated upright in its own local space, plus the translation
/// and (optional) rotation needed to place it in the scene — everything
/// [radialPin] and [tubeSegment]'s callers need to build a [Node3D]
/// directly, without baking the transform into vertex data themselves.
class OrientedMesh {
  const OrientedMesh({
    required this.mesh,
    required this.translation,
    required this.rotation,
  });

  final MeshData mesh;
  final Vec3 translation;

  /// glTF quaternion `[x, y, z, w]`, or `null` for no rotation.
  final List<double>? rotation;
}
