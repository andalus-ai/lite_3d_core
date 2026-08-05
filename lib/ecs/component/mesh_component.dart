import '../../scene/mesh_data.dart';
import '../component.dart';

/// Mesh reference component.
class MeshComponent implements Component {
  const MeshComponent({required this.mesh});

  final MeshData mesh;

  MeshComponent copyWith({MeshData? mesh}) {
    return MeshComponent(mesh: mesh ?? this.mesh);
  }
}
