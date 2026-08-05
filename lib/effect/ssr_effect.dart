import 'post_process_effect.dart';

/// SSR (Screen Space Reflections)
class SSREffect extends PostProcessEffect {
  const SSREffect({
    this.rayCount = 16,
    this.maxDistance = 10.0,
    this.roughness = 0.5,
  });

  final int rayCount;
  final double maxDistance;
  final double roughness;

  @override
  dynamic apply(dynamic input) {
    return input;
  }
}
