import 'material_3d.dart';
import 'mesh_data.dart';
import 'vec_3d.dart';

/// One placed mesh instance in the scene.
class Node3D {
  const Node3D({
    required this.name,
    required this.mesh,
    required this.material,
    this.translation = Vec3.zero,
    this.rotation,
    this.datumId,
    this.seriesId,
    this.animatable = true,
  });

  final String name;
  final MeshData mesh;
  final Material3D material;
  final Vec3 translation;

  /// glTF quaternion `[x, y, z, w]`, or `null` for no rotation (the glTF
  /// default, equivalent to `[0, 0, 0, 1]`). Because glTF's node TRS
  /// order applies scale in *local* space before rotation, a node built
  /// with this — e.g. `MeshBuilder.radialPin`'s plain upright post, tilted
  /// into place via rotation instead of having its vertices baked at an
  /// angle — can still use the shared "growIn" `scale.y` animation
  /// correctly: scaling still happens along the mesh's own local up axis,
  /// which rotation then points wherever it needs to. See
  /// `MeshBuilder.quaternionFromUp` for how these get built.
  final List<double>? rotation;

  /// Optional identifiers so a future picking/interaction layer can map
  /// a rendered node back to the chart datum it represents. Not consumed
  /// by the current glTF export (glTF has no concept of this), but kept
  /// on the Dart-side scene graph for tooltip/legend wiring.
  final String? datumId;
  final String? seriesId;

  /// Whether [GlbWriter] should include this node in the baked
  /// "growIn" entrance animation (see glb_writer.dart). Data nodes
  /// (bars, slices) default to `true`; structural nodes like the
  /// ground plate should pass `false`.
  final bool animatable;
}
