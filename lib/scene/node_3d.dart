import 'dart:math' as math;

import 'material_3d.dart';
import 'mesh_data.dart';
import 'vec_3d.dart';

/// One placed mesh instance in the scene.
///
/// Transform convention matches glTF: scale and rotation act in local space,
/// then translation is applied. [pivot] is an engine-side pivot offset; the
/// GLB writer folds it into the exported translation because glTF nodes do
/// not have a pivot property.
class Node3D {
  const Node3D({
    required this.name,
    required this.mesh,
    required this.material,
    this.translation = Vec3.zero,
    this.rotation,
    this.scale = Vec3.one,
    this.pivot = Vec3.zero,
    this.datumId,
    this.seriesId,
    this.animatable = true,
    this.children = const [],
  });

  final String name;
  final MeshData mesh;
  final Material3D material;
  final Vec3 translation;

  /// glTF quaternion [x, y, z, w]. Null means identity rotation.
  final List<double>? rotation;

  /// Local-space scale, applied before rotation.
  final Vec3 scale;

  /// Local-space point that remains fixed by scale and rotation.
  ///
  /// The transformed point is translation + pivot + rotation(scale(point -
  /// pivot)). GLB export converts this pivot representation into standard
  /// TRS translation without changing the visible geometry.
  final Vec3 pivot;

  /// Optional identifiers for chart datum/series interaction.
  final String? datumId;
  final String? seriesId;

  /// Whether [GlbWriter] includes this node in entrance animation.
  final bool animatable;

  /// Optional child nodes. Empty by default, preserving the flat-scene path.
  /// A node tree must not contain cycles or reuse one node under multiple parents.
  final List<Node3D> children;

  /// Transforms a local-space point into scene/world space.
  Vec3 transformPoint(Vec3 point) {
    final relative = Vec3(
      (point.x - pivot.x) * scale.x,
      (point.y - pivot.y) * scale.y,
      (point.z - pivot.z) * scale.z,
    );
    final rotated = _rotate(relative, rotation);
    return translation + pivot + rotated;
  }

  /// A normalized glTF quaternion, or null when rotation is identity or
  /// invalid. The public [rotation] list is retained for compatibility.
  List<double>? get gltfRotation {
    final value = rotation;
    if (value == null || value.length != 4) return null;
    final length = math.sqrt(
      value[0] * value[0] +
          value[1] * value[1] +
          value[2] * value[2] +
          value[3] * value[3],
    );
    if (!length.isFinite || length < 1e-12) return null;
    var normalized = value.map((component) => component / length).toList();
    // q and -q encode the same rotation. Canonicalize the sign so equivalent
    // transforms produce stable GLB output and identity is omitted.
    if (normalized[3] < 0) {
      normalized = normalized.map((component) => -component).toList();
    }
    final isIdentity = normalized[0].abs() < 1e-12 &&
        normalized[1].abs() < 1e-12 &&
        normalized[2].abs() < 1e-12 &&
        (normalized[3] - 1).abs() < 1e-12;
    return isIdentity ? null : normalized;
  }

  /// Translation to write to a glTF node while preserving [pivot].
  Vec3 get gltfTranslation {
    final scaledPivot = Vec3(
      pivot.x * scale.x,
      pivot.y * scale.y,
      pivot.z * scale.z,
    );
    final rotatedPivot = _rotate(scaledPivot, rotation);
    return translation + pivot - rotatedPivot;
  }

  static Vec3 _rotate(Vec3 value, List<double>? quaternion) {
    if (quaternion == null || quaternion.length != 4) return value;
    final x = quaternion[0];
    final y = quaternion[1];
    final z = quaternion[2];
    final w = quaternion[3];
    final length = math.sqrt(x * x + y * y + z * z + w * w);
    if (!length.isFinite || length < 1e-12) return value;

    final qx = x / length;
    final qy = y / length;
    final qz = z / length;
    final qw = w / length;

    final tx = 2 * (qy * value.z - qz * value.y);
    final ty = 2 * (qz * value.x - qx * value.z);
    final tz = 2 * (qx * value.y - qy * value.x);

    return Vec3(
      value.x + qw * tx + (qy * tz - qz * ty),
      value.y + qw * ty + (qz * tx - qx * tz),
      value.z + qw * tz + (qx * ty - qy * tx),
    );
  }
}
