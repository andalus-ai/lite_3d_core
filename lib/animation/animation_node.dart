/// Base class for animation nodes
abstract class AnimationNode {
  const AnimationNode({required this.name, this.weight = 1.0});

  final String name;
  final double weight;

  Map<String, dynamic> evaluate(double time);
}
