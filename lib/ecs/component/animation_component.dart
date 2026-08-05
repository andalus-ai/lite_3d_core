import '../component.dart';

/// Animation component for entities that can be animated.
class AnimationComponent implements Component {
  const AnimationComponent({
    this.animated = true,
    this.animationClip,
    this.weight = 1.0,
  });

  final bool animated;
  final String? animationClip;
  final double weight;

  AnimationComponent copyWith({
    bool? animated,
    String? animationClip,
    double? weight,
  }) {
    return AnimationComponent(
      animated: animated ?? this.animated,
      animationClip: animationClip ?? this.animationClip,
      weight: weight ?? this.weight,
    );
  }
}
