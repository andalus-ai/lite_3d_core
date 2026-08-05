import 'post_process_effect.dart';

/// Bloom effect
class BloomEffect extends PostProcessEffect {
  const BloomEffect({
    this.intensity = 1.0,
    this.threshold = 0.5,
    this.radius = 0.5,
  });

  final double intensity;
  final double threshold;
  final double radius;

  @override
  dynamic apply(dynamic input) {
    // Implementation would depend on renderer
    return input;
  }
}
