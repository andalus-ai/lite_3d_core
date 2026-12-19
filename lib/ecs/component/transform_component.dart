import '../../scene/vec_3d.dart';
import '../component.dart';

/// Transform component: position, rotation, scale in local space.
///
/// Uses quaternion rotation for gimbal-lock-free orientation.
/// Quaternion format is [x, y, z, w] matching glTF convention.
class TransformComponent implements Component {
  const TransformComponent({
    this.position = Vec3.zero,
    this.rotation = const [0, 0, 0, 1],
    this.scale = Vec3.one,
    this.pivot = Vec3.zero,
  });

  final Vec3 position;
  final List<double> rotation; // quaternion [x, y, z, w]
  final Vec3 scale;
  final Vec3 pivot;

  TransformComponent copyWith({
    Vec3? position,
    List<double>? rotation,
    Vec3? scale,
    Vec3? pivot,
  }) {
    return TransformComponent(
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      pivot: pivot ?? this.pivot,
    );
  }

  /// Returns true if this transform is identity (no transformation).
  bool get isIdentity =>
      position == Vec3.zero &&
      pivot == Vec3.zero &&
      scale == Vec3.one &&
      rotation.length == 4 &&
      rotation[0].abs() < 1e-10 &&
      rotation[1].abs() < 1e-10 &&
      rotation[2].abs() < 1e-10 &&
      (rotation[3] - 1.0).abs() < 1e-10;
}
