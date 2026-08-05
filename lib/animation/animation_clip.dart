import 'animation_track.dart';

/// An animation clip containing multiple tracks.
class AnimationClip {
  const AnimationClip({
    required this.name,
    required this.tracks,
    this.duration,
    this.loop = false,
  });

  /// Name of this animation clip.
  final String name;

  /// All animation tracks in this clip.
  final List<AnimationTrack> tracks;

  /// Optional explicit duration (auto-calculated if null).
  final double? duration;

  /// Whether this animation should loop.
  final bool loop;

  /// Gets the total duration of this clip.
  double get computedDuration {
    if (duration != null) return duration!;
    if (tracks.isEmpty) return 0.0;
    return tracks.map((t) => t.duration).reduce((a, b) => a > b ? a : b);
  }

  /// Evaluates all tracks at a specific time and returns the results.
  Map<String, dynamic> evaluate(double time) {
    final result = <String, dynamic>{};
    for (final track in tracks) {
      // Use reflection-like approach via targetPath
      result[track.targetPath] = _evaluateTrack(track, time);
    }
    return result;
  }

  dynamic _evaluateTrack(AnimationTrack track, double time) {
    // This would be implemented with proper type handling
    // For now, delegate to the track's method
    return track.getValueAtTime(time);
  }
}
