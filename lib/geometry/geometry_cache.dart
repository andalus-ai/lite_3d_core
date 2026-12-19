/// Geometry cache for reusing common mesh primitives.
///
/// Modern engines never regenerate identical meshes. This cache stores
/// pre-built primitive meshes that can be reused across multiple entities,
/// reducing memory usage and improving performance.
library;

import '../scene/mesh_builder.dart';
import '../scene/mesh_data.dart';

/// Cache of commonly used geometry primitives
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

  // Shared instance
  static GeometryCache? _instance;
  static GeometryCache get shared => _instance ??= GeometryCache();

  // Cached meshes
  late MeshData _cube;
  late MeshData _sphere;
  late MeshData _cylinder;
  late MeshData _plane;

  // Custom mesh cache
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
    _cylinder = MeshBuilder.cuboid(sizeX: 1.0, sizeY: 1.0, sizeZ: 1.0);
    _plane = MeshBuilder.groundPlane(width: 1.0, depth: 1.0, thickness: 0.01);
  }

  /// Gets a cached mesh by name or creates it
  MeshData getOrCreate(String key, MeshData Function() builder) {
    return _customMeshes.putIfAbsent(key, builder);
  }

  /// Gets a cached mesh by name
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

  /// Clears all cached meshes
  void clear() {
    _customMeshes.clear();
    _initialize();
  }
}

/// Global shared geometry cache instance.
GeometryCache? _sharedGeometryCache;

/// Returns the shared geometry cache instance.
GeometryCache get sharedGeometryCache {
  _sharedGeometryCache ??= GeometryCache();
  return _sharedGeometryCache!;
}

/// Sets the shared geometry cache instance (for testing or custom configuration).
void setSharedGeometryCache(GeometryCache cache) {
  _sharedGeometryCache = cache;
}
