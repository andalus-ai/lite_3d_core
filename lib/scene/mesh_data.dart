/// Raw triangle-mesh data: positions/normals are flat `x,y,z` triples,
/// indices are triangle-list indices into those triples.
class MeshData {
  const MeshData({
    required this.positions,
    required this.normals,
    required this.indices,
  });

  final List<double> positions; // length = 3 * vertexCount
  final List<double> normals; // length = 3 * vertexCount
  final List<int> indices; // length = 3 * triangleCount

  int get vertexCount => positions.length ~/ 3;
}
