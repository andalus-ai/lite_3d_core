import 'join.dart';

/// Skeleton for skeletal animation
class Skeleton {
  const Skeleton({required this.joints, required this.inverseBindMatrices});

  final List<Joint> joints;
  final List<List<double>> inverseBindMatrices;

  /// Gets the joint by name
  Joint? getJoint(String name) {
    try {
      return joints.firstWhere((j) => j.name == name);
    } catch (_) {
      return null;
    }
  }

  /// Gets the joint index by name
  int? getJointIndex(String name) {
    for (var i = 0; i < joints.length; i++) {
      if (joints[i].name == name) return i;
    }
    return null;
  }
}
