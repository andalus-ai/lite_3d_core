import '../../scene/vec_3d.dart';
import '../animation_track.dart';

/// Track for animating transform properties.
class TransformTrack extends AnimationTrack<Vec3> {
  const TransformTrack({required super.targetPath, required super.keyframes});
}
