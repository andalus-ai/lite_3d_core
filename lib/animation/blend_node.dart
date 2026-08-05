import 'animation_node.dart';

/// Blend node that blends multiple animations
class BlendNode extends AnimationNode {
  const BlendNode({
    required super.name,
    required this.children,
    super.weight = 1.0,
    this.blendMode = BlendMode.linear,
  });

  final List<AnimationNode> children;
  final BlendMode blendMode;

  @override
  Map<String, dynamic> evaluate(double time) {
    final result = <String, dynamic>{};

    if (children.isEmpty) return result;
    if (children.length == 1) return children.first.evaluate(time);

    // Blend all children
    final totalWeight = children.fold(0.0, (sum, c) => sum + c.weight);
    if (totalWeight <= 0) return children.first.evaluate(time);

    for (final child in children) {
      final childResult = child.evaluate(time);
      final blendWeight = child.weight / totalWeight;

      for (final entry in childResult.entries) {
        if (result.containsKey(entry.key)) {
          // Blend the values
          final existing = result[entry.key];
          if (existing is num && entry.value is num) {
            result[entry.key] =
                existing + (entry.value - existing) * blendWeight;
          }
        } else {
          result[entry.key] = entry.value;
        }
      }
    }

    return result;
  }
}

enum BlendMode { linear, additive, subtractive }
