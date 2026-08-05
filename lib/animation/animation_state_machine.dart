import 'animation_clip.dart';
import 'animation_state.dart';
import 'transition.dart';

/// Animation state machine for complex animation control
class AnimationStateMachine {
  AnimationStateMachine({
    required this.initialState,
    this.defaultTransition = const Transition(),
  });

  final String initialState;
  final Transition defaultTransition;
  final Map<String, AnimationState> _states = {};
  String? _currentState;
  String? _previousState;

  /// Adds a state
  void addState(AnimationState state) {
    _states[state.name] = state;
  }

  /// Transitions to a new state
  void transitionTo(String stateName, {bool force = false}) {
    if (!force && _currentState == stateName) return;
    if (!_states.containsKey(stateName)) {
      throw StateError('State "$stateName" not found');
    }

    _previousState = _currentState;
    _currentState = stateName;

    // Handle state entry/exit
    if (_previousState != null) {
      _states[_previousState]!.onExit?.call();
    }
    _states[stateName]!.onEnter?.call();
  }

  /// Updates the state machine
  void update(double deltaTime) {
    if (_currentState == null) {
      transitionTo(initialState);
      return;
    }

    final state = _states[_currentState]!;
    state.update?.call(deltaTime);

    // Check for transitions
    for (final transition in state.transitions) {
      if (transition.condition?.call() ?? false) {
        transitionTo(transition.target!);
        break;
      }
    }
  }

  /// Gets the current animation clip
  AnimationClip? get currentClip {
    if (_currentState == null) return null;
    return _states[_currentState]!.clip;
  }
}
