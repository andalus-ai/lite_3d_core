import '../ecs/component/transform_component.dart';

/// A joint in the skeleton
class Joint {
  const Joint({
    required this.name,
    required this.parentIndex,
    required this.transform,
  });

  final String name;
  final int parentIndex; // -1 for root
  final TransformComponent transform;
}
