import 'post_process_effect.dart';

/// Tone mapping
class ToneMappingEffect extends PostProcessEffect {
  const ToneMappingEffect({
    this.mode = ToneMappingMode.aces,
    this.exposure = 1.0,
    this.whitePoint = 1.0,
  });

  final ToneMappingMode mode;
  final double exposure;
  final double whitePoint;

  @override
  dynamic apply(dynamic input) {
    return input;
  }
}

enum ToneMappingMode { linear, reinhard, aces, unreal, hable }
