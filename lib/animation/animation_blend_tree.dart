import 'animation_node.dart';

/// Animation blending tree for complex animations
class AnimationBlendTree {
  final String name;
  final List<AnimationNode> nodes;
  final Map<String, double> parameters;

  AnimationBlendTree({
    required this.name,
    List<AnimationNode>? nodes,
    this.parameters = const {},
  }) : nodes = nodes ?? [];

  /// Adds a node to the blend tree
  void addNode(AnimationNode node) {
    nodes.add(node);
  }

  /// Evaluates the blend tree at a given time
  Map<String, dynamic> evaluate(double time) {
    final result = <String, dynamic>{};
    for (final node in nodes) {
      final value = node.evaluate(time);
      result.addAll(value);
    }
    return result;
  }
}
