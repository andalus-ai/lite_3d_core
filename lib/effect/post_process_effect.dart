/// Post-processing effects
abstract class PostProcessEffect {
  const PostProcessEffect();

  /// Applies the effect
  dynamic apply(dynamic input);
}
