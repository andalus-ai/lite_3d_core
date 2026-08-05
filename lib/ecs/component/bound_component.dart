import '../../scene/vec_3d.dart';
import '../component.dart';

/// Bounding box component for spatial queries and frustum culling.
class BoundsComponent implements Component {
  const BoundsComponent({required this.min, required this.max});

  final Vec3 min;
  final Vec3 max;

  Vec3 get center =>
      Vec3((min.x + max.x) / 2, (min.y + max.y) / 2, (min.z + max.z) / 2);

  Vec3 get size => Vec3(max.x - min.x, max.y - min.y, max.z - min.z);

  BoundsComponent copyWith({Vec3? min, Vec3? max}) {
    return BoundsComponent(min: min ?? this.min, max: max ?? this.max);
  }

  /// Tests if a point is inside this bounding box.
  bool containsPoint(Vec3 point) {
    return point.x >= min.x &&
        point.x <= max.x &&
        point.y >= min.y &&
        point.y <= max.y &&
        point.z >= min.z &&
        point.z <= max.z;
  }

  /// Tests if this bounds intersects another.
  bool intersects(BoundsComponent other) {
    return min.x <= other.max.x &&
        max.x >= other.min.x &&
        min.y <= other.max.y &&
        max.y >= other.min.y &&
        min.z <= other.max.z &&
        max.z >= other.min.z;
  }
}
