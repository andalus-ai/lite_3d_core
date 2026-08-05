import 'dart:ui';

import 'animation_clip.dart';
import 'transition.dart';

/// Animation state
class AnimationState {
  const AnimationState({
    required this.name,
    required this.clip,
    this.onEnter,
    this.onExit,
    this.update,
    this.transitions = const [],
  });

  final String name;
  final AnimationClip clip;
  final VoidCallback? onEnter;
  final VoidCallback? onExit;
  final void Function(double deltaTime)? update;
  final List<Transition> transitions;
}
