import 'skeleton.dart';

/// Skin for attaching to mesh
class Skin {
  const Skin({
    required this.skeleton,
    required this.jointIndices,
    required this.weights,
  });

  final Skeleton skeleton;
  final List<List<int>> jointIndices; // Per vertex
  final List<List<double>> weights; // Per vertex
}
