import 'vec_3d.dart';

/// Axis-aligned bounding box
class Bounds {
  const Bounds({required this.min, required this.max});

  final Vec3 min;
  final Vec3 max;

  /// Creates bounds from a list of points
  factory Bounds.fromPoints(List<Vec3> points) {
    if (points.isEmpty) {
      return const Bounds(min: Vec3.zero, max: Vec3.zero);
    }

    var minX = double.infinity;
    var minY = double.infinity;
    var minZ = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    var maxZ = double.negativeInfinity;

    for (final p in points) {
      if (p.x < minX) minX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.z < minZ) minZ = p.z;
      if (p.x > maxX) maxX = p.x;
      if (p.y > maxY) maxY = p.y;
      if (p.z > maxZ) maxZ = p.z;
    }

    return Bounds(min: Vec3(minX, minY, minZ), max: Vec3(maxX, maxY, maxZ));
  }

  /// Gets the center of the bounds
  Vec3 get center =>
      Vec3((min.x + max.x) / 2, (min.y + max.y) / 2, (min.z + max.z) / 2);

  /// Gets the size of the bounds
  Vec3 get size => Vec3(max.x - min.x, max.y - min.y, max.z - min.z);

  /// Gets the radius of the bounds (for camera positioning)
  double get radius => size.length / 2;

  /// Checks if this bounds intersects another
  bool intersects(Bounds other) {
    return min.x <= other.max.x &&
        max.x >= other.min.x &&
        min.y <= other.max.y &&
        max.y >= other.min.y &&
        min.z <= other.max.z &&
        max.z >= other.min.z;
  }

  /// Checks if a point is inside this bounds
  bool contains(Vec3 point) {
    return point.x >= min.x &&
        point.x <= max.x &&
        point.y >= min.y &&
        point.y <= max.y &&
        point.z >= min.z &&
        point.z <= max.z;
  }

  /// Expands bounds to include a point
  Bounds expand(Vec3 point) {
    return Bounds(
      min: Vec3(
        min.x < point.x ? min.x : point.x,
        min.y < point.y ? min.y : point.y,
        min.z < point.z ? min.z : point.z,
      ),
      max: Vec3(
        max.x > point.x ? max.x : point.x,
        max.y > point.y ? max.y : point.y,
        max.z > point.z ? max.z : point.z,
      ),
    );
  }

  /// Expands bounds by a margin
  Bounds expandBy(double margin) {
    return Bounds(
      min: Vec3(min.x - margin, min.y - margin, min.z - margin),
      max: Vec3(max.x + margin, max.y + margin, max.z + margin),
    );
  }

  @override
  String toString() => 'Bounds(min: $min, max: $max)';
}
