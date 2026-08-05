import '../scene/mesh_data.dart';

/// Mesh with skinning data
class SkinnedMeshData extends MeshData {
  const SkinnedMeshData({
    required super.positions,
    required super.normals,
    required super.indices,
    required this.jointIndices,
    required this.weights,
    this.jointIndicesOffset = 0,
    this.weightsOffset = 0,
  });

  final List<int> jointIndices; // Flat list of 4 indices per vertex
  final List<double> weights; // Flat list of 4 weights per vertex
  final int jointIndicesOffset;
  final int weightsOffset;

  /// Gets joint indices for a vertex
  List<int> getJointIndicesForVertex(int vertexIndex) {
    final start = vertexIndex * 4 + jointIndicesOffset;
    return jointIndices.sublist(start, start + 4);
  }

  /// Gets weights for a vertex
  List<double> getWeightsForVertex(int vertexIndex) {
    final start = vertexIndex * 4 + weightsOffset;
    return weights.sublist(start, start + 4);
  }
}
