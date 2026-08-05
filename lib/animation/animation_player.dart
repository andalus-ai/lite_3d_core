import 'dart:ui';

import 'animation_clip.dart';

/// Animation player for controlling playback.
class AnimationPlayer {
  AnimationPlayer({this.autoPlay = false, this.speed = 1.0}) {
    if (autoPlay) {
      play();
    }
  }

  /// Current animation clip being played.
  AnimationClip? _currentClip;

  /// Current playback time in seconds.
  double _currentTime = 0.0;

  /// Playback state.
  bool _isPlaying = false;

  /// Whether to auto-play when a clip is set.
  final bool autoPlay;

  /// Playback speed multiplier (1.0 = normal speed).
  final double speed;

  /// Callback fired when animation completes.
  VoidCallback? onComplete;

  /// Callback fired on each frame update.
  void Function(double time)? onUpdate;

  /// Gets the currently playing clip.
  AnimationClip? get currentClip => _currentClip;

  /// Gets whether the animation is currently playing.
  bool get isPlaying => _isPlaying;

  /// Gets the current playback time.
  double get currentTime => _currentTime;

  /// Sets and plays an animation clip.
  void setClip(AnimationClip clip) {
    _currentClip = clip;
    _currentTime = 0.0;
    if (autoPlay) {
      play();
    }
  }

  /// Starts playback.
  void play() {
    if (_currentClip == null) {
      throw StateError('No animation clip set');
    }
    _isPlaying = true;
  }

  /// Pauses playback.
  void pause() {
    _isPlaying = false;
  }

  /// Stops playback and resets time.
  void stop() {
    _isPlaying = false;
    _currentTime = 0.0;
  }

  /// Seeks to a specific time.
  void seek(double time) {
    if (_currentClip == null) return;
    _currentTime = time.clamp(0.0, _currentClip!.computedDuration);
  }

  /// Updates the animation by a delta time.
  void update(double deltaTime) {
    if (!_isPlaying || _currentClip == null) return;

    _currentTime += deltaTime * speed;

    final duration = _currentClip!.computedDuration;

    if (_currentTime >= duration) {
      if (_currentClip!.loop) {
        _currentTime = _currentTime % duration;
      } else {
        _currentTime = duration;
        _isPlaying = false;
        onComplete?.call();
      }
    }

    onUpdate?.call(_currentTime);
  }

  /// Gets the evaluated state at current time.
  Map<String, dynamic> getCurrentState() {
    if (_currentClip == null) return {};
    return _currentClip!.evaluate(_currentTime);
  }
}
