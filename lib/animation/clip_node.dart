import 'animation_clip.dart';
import 'animation_node.dart';

/// Single animation clip node
class ClipNode extends AnimationNode {
  const ClipNode({
    required super.name,
    required this.clip,
    super.weight = 1.0,
    this.timeScale = 1.0,
  });

  final AnimationClip clip;
  final double timeScale;

  @override
  Map<String, dynamic> evaluate(double time) {
    return clip.evaluate(time * timeScale);
  }
}
