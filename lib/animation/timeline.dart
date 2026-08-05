import 'dart:ui';

import 'animation_clip.dart';

/// Timeline for managing multiple animation clips and sequences.
class Timeline {
  Timeline();

  final List<_TimelineEvent> _events = [];
  double _currentTime = 0.0;
  bool _isPlaying = false;

  /// Adds a clip to the timeline at a specific start time.
  void addClip(
    AnimationClip clip, {
    double startTime = 0.0,
    double weight = 1.0,
  }) {
    _events.add(
      _TimelineEvent(clip: clip, startTime: startTime, weight: weight),
    );
  }

  /// Adds a callback event at a specific time.
  void addEvent(double time, VoidCallback callback) {
    _events.add(
      _TimelineEvent(clip: null, startTime: time, callback: callback),
    );
  }

  /// Starts timeline playback.
  void play() {
    _isPlaying = true;
  }

  /// Pauses timeline playback.
  void pause() {
    _isPlaying = false;
  }

  /// Stops timeline and resets time.
  void stop() {
    _isPlaying = false;
    _currentTime = 0.0;
  }

  /// Updates timeline by delta time.
  void update(double deltaTime) {
    if (!_isPlaying) return;

    _currentTime += deltaTime;

    for (final event in _events) {
      if (event.clip != null) {
        final localTime = _currentTime - event.startTime;
        if (localTime >= 0 && localTime <= event.clip!.computedDuration) {
          // Evaluate clip at local time
          event.clip!.evaluate(localTime);
        }
      } else if (event.callback != null && _currentTime >= event.startTime) {
        event.callback!();
      }
    }
  }

  /// Gets total duration of the timeline.
  double get duration {
    if (_events.isEmpty) return 0.0;
    return _events
        .where((e) => e.clip != null)
        .map((e) => e.startTime + e.clip!.computedDuration)
        .reduce((a, b) => a > b ? a : b);
  }
}

class _TimelineEvent {
  _TimelineEvent({
    required this.clip,
    required this.startTime,
    this.weight = 1.0,
    this.callback,
  });

  final AnimationClip? clip;
  final double startTime;
  final double weight;
  final VoidCallback? callback;
}
