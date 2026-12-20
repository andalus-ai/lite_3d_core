/// Geometry cache for reusing common mesh primitives.
library;

import '../scene/mesh_builder.dart';
import '../scene/mesh_data.dart';

/// Cache of commonly used geometry primitives.
class GeometryCache {
  GeometryCache({
    this.cubeSegments = 1,
    this.sphereStacks = 24,
    this.sphereSlices = 48,
  }) {
    _initialize();
  }

  final int cubeSegments;
  final int sphereStacks;
  final int sphereSlices;

  /// The package-wide shared cache. Use [setSharedGeometryCache] when
  /// replacing it for tests or application-specific configuration.
  static GeometryCache get shared => sharedGeometryCache;

  late MeshData _cube;
  late MeshData _sphere;
  late MeshData _cylinder;
  late MeshData _plane;

  // Custom meshes are intentionally caller-managed for now. A bounded/LRU
  // policy needs an explicit memory budget and eviction contract.
  final Map<String, MeshData> _customMeshes = {};

  MeshData get cube => _cube;
  MeshData get sphere => _sphere;
  MeshData get cylinder => _cylinder;
  MeshData get plane => _plane;

  void _initialize() {
    _cube = MeshBuilder.cuboid(sizeX: 1.0, sizeY: 1.0, sizeZ: 1.0);
    _sphere = MeshBuilder.sphere(
      radius: 1.0,
      stacks: sphereStacks,
      slices: sphereSlices,
    );
    _cylinder = MeshBuilder.pieSlice(
      startAngleDeg: 0,
      endAngleDeg: 360,
      outerRadius: 0.5,
      height: 1.0,
    );
    _plane = MeshBuilder.groundPlane(width: 1.0, depth: 1.0, thickness: 0.01);
  }

  /// Gets a cached mesh by name or creates it once.
  MeshData getOrCreate(String key, MeshData Function() builder) {
    return _customMeshes.putIfAbsent(key, builder);
  }

  /// Gets a built-in or custom cached mesh by name.
  MeshData? get(String name) {
    switch (name.toLowerCase()) {
      case 'cube':
        return _cube;
      case 'sphere':
        return _sphere;
      case 'cylinder':
        return _cylinder;
      case 'plane':
        return _plane;
      default:
        return _customMeshes[name];
    }
  }

  /// Clears custom meshes and rebuilds the built-in primitives.
  void clear() {
    _customMeshes.clear();
    _initialize();
  }
}

GeometryCache? _sharedGeometryCache;

/// Returns the one shared cache used by both public access patterns.
GeometryCache get sharedGeometryCache {
  return _sharedGeometryCache ??= GeometryCache();
}

/// Replaces the package-wide shared cache (primarily useful for tests and
/// applications that need custom primitive tessellation).
void setSharedGeometryCache(GeometryCache cache) {
  _sharedGeometryCache = cache;
}
