/// Minimal, engine-independent scene graph.
///
/// This mirrors the "Scene / Node / Mesh / Material / Camera / Light"
/// separation described in the Tenun 3D architecture note: charts never
/// know about glTF directly, they only build a [Scene3D]. A separate
/// exporter (see `../gltf/glb_writer.dart`) turns the scene into bytes.
library;

import 'dart:math' as math;

import '../camera/camera_3d.dart';
import '../camera/orbit_camera.dart';
import '../ecs/component/material_component.dart';
import '../ecs/component/mesh_component.dart';
import '../ecs/component/metadata_component.dart';
import '../ecs/component/tag_component.dart';
import '../ecs/component/transform_component.dart';
import '../ecs/entity.dart';
import '../geometry/geometry_ops.dart';
import '../lighting/lighting_config.dart';
import 'environment.dart';
import 'material_3d.dart';
import 'mesh_data.dart';
import 'node_3d.dart';
import 'vec_3d.dart';

/// Everything needed to render one chart as a 3D scene.
/// Generic scene graph - no chart dependencies
/// Enhanced with ECS support while maintaining backward compatibility
class Scene3D {
  Scene3D({
    List<Node3D>? nodes,
    this.name = 'scene',
    this.lighting,
    this.camera,
    this.environment,
    List<Entity>? entities,
  }) : _nodes = List.from(nodes ?? []),
       _entities = List.from(entities ?? []) {
    _indexInitialHierarchy();
    _syncNodesFromEntities();
  }

  final String name;
  final LightingConfig? lighting;
  final Camera3D? camera;
  final Environment? environment;

  // Backward compatible node list
  final List<Node3D> _nodes;

  // New ECS support
  final List<Entity> _entities;

  final Map<Node3D, List<Node3D>> _childrenByNode = {};
  final Map<Node3D, Node3D?> _parentByNode = {};
  final Map<Node3D, List<Node3D>> _ancestorCache = {};
  (Vec3, Vec3)? _boundsCache;
  int _revision = 0;

  int get revision => _revision;

  void _invalidateDerivedData() {
    _revision++;
    _ancestorCache.clear();
    _boundsCache = null;
  }

  void _indexInitialHierarchy() {
    final visiting = <Node3D>{};
    final visited = <Node3D>{};
    void visit(Node3D node, Node3D? parent) {
      if (!visiting.add(node)) throw StateError('Cycle at ${node.name}');
      if (!visited.add(node)) throw StateError('Node has multiple parents: ${node.name}');
      _parentByNode[node] = parent;
      _childrenByNode[node] = List<Node3D>.from(node.children);
      for (final child in node.children) { visit(child, node); }
      visiting.remove(node);
    }
    for (final root in _nodes) { visit(root, null); }
  }

  /// Gets all nodes (backward compatible)
  List<Node3D> get nodes => List.unmodifiable(_nodes);

  /// Returns the depth-first node list, including descendants.
  ///
  /// The returned list is a snapshot. Cycles and shared child instances are
  /// rejected because glTF and world-transform semantics require a tree.
  List<Node3D> get allNodes {
    final result = <Node3D>[];
    final visiting = <Node3D>{};
    final visited = <Node3D>{};
    void visit(Node3D node) {
      if (visiting.contains(node)) {
        throw StateError('Scene graph cycle detected at node ${node.name}');
      }
      if (!visited.add(node)) {
        throw StateError('Node instance ${node.name} has more than one parent');
      }
      visiting.add(node);
      result.add(node);
      for (final child in node.children) {
        visit(child);
      }
      visiting.remove(node);
    }
    for (final root in _nodes) {
      visit(root);
    }
    return List.unmodifiable(result);
  }

  /// Transforms [point] through [ancestors] from the immediate parent outward.
  Vec3 transformPointToWorld(Node3D node, Vec3 point) {
    var transformed = node.transformPoint(point);
    final chain = <Node3D>[];
    final visiting = <Node3D>{};
    bool find(Node3D current, List<Node3D> path) {
      if (!visiting.add(current)) {
        throw StateError('Scene graph cycle detected at node ${current.name}');
      }
      try {
        if (identical(current, node)) {
          chain.addAll(path);
          return true;
        }
        for (final child in current.children) {
          if (find(child, [...path, current])) return true;
        }
        return false;
      } finally {
        visiting.remove(current);
      }
    }

    var found = false;
    for (final root in _nodes) {
      if (find(root, [])) {
        found = true;
        break;
      }
    }
    if (!found) {
      throw ArgumentError('Node is not part of this scene');
    }
    for (final parent in chain.reversed) {
      transformed = parent.transformPoint(transformed);
    }
    return transformed;
  }

  /// Gets all entities (new ECS approach)
  List<Entity> get entities => List.unmodifiable(_entities);

  /// Gets all meshes in the scene
  List<MeshData> get meshes => _nodes.map((n) => n.mesh).toList();

  /// Gets all materials in the scene
  List<Material3D> get materials => _nodes.map((n) => n.material).toList();

  /// Adds a node (backward compatible)
  void addNode(Node3D node) {
    _nodes.add(node);
  }

  /// Adds multiple nodes
  void addNodes(List<Node3D> nodes) {
    _nodes.addAll(nodes);
  }

  /// Adds an entity (new ECS approach)
  void addEntity(Entity entity) {
    _entities.add(entity);
    _syncNodeFromEntity(entity);
  }

  /// Adds multiple entities
  void addEntities(List<Entity> entities) {
    for (final entity in entities) {
      addEntity(entity);
    }
  }

  /// Converts an entity to a Node3D and adds it
  void _syncNodeFromEntity(Entity entity) {
    final meshComp = entity.getComponent<MeshComponent>();
    final materialComp = entity.getComponent<MaterialComponent>();
    final transformComp = entity.getComponent<TransformComponent>();
    final metadataComp = entity.getComponent<MetadataComponent>();
    final tagComp = entity.getComponent<TagComponent>();

    if (meshComp != null && materialComp != null) {
      // Build name from available data
      final parts = <String>[];

      // Add tag if present
      if (tagComp != null) {
        parts.add(tagComp.tag);
      }

      // Add datum ID if present
      if (metadataComp?.datumId != null) {
        parts.add(metadataComp!.datumId!);
      }

      // Add entity ID if no other identifiers
      if (parts.isEmpty && entity.id != null) {
        parts.add('entity_${entity.id!.value}');
      }

      // Fallback
      if (parts.isEmpty) {
        // Keep fallback names deterministic for reproducible scene builds.
        // The current node count also keeps anonymous entities distinct in
        // insertion order within this scene.
        parts.add('entity_${_nodes.length}');
      }

      final entityName = parts.join('_');

      final node = Node3D(
        name: entityName,
        mesh: meshComp.mesh,
        material: materialComp.material,
        translation: transformComp?.position ?? Vec3.zero,
        rotation: transformComp?.rotation,
        scale: transformComp?.scale ?? Vec3.one,
        pivot: transformComp?.pivot ?? Vec3.zero,
        datumId: metadataComp?.datumId,
        seriesId: metadataComp?.seriesId,
        animatable: true,
        // Remove entityId - Node3D doesn't have this parameter
      );
      _nodes.add(node);
    }
  }

  /// Sync all entities to nodes
  void _syncNodesFromEntities() {
    for (final entity in _entities) {
      _syncNodeFromEntity(entity);
    }
  }

  /// Computes the world-space, axis-aligned bounding box of the scene.
  ///
  /// Each local mesh AABB's eight corners are transformed by the node's full
  /// pivot/scale/rotation/translation contract. This is conservative for the
  /// mesh and exact for its local AABB under an affine transform.
  (Vec3 min, Vec3 max) get boundingBox {
    if (_nodes.isEmpty) return (Vec3.zero, Vec3.zero);

    var minX = double.infinity, minY = double.infinity, minZ = double.infinity;
    var maxX = double.negativeInfinity,
        maxY = double.negativeInfinity,
        maxZ = double.negativeInfinity;

    for (final node in allNodes) {
      final (localMin, localMax) = GeometryOps.boundingBox(node.mesh);
      for (var corner = 0; corner < 8; corner++) {
        final point = transformPointToWorld(node,
          Vec3(
            (corner & 1) == 0 ? localMin.x : localMax.x,
            (corner & 2) == 0 ? localMin.y : localMax.y,
            (corner & 4) == 0 ? localMin.z : localMax.z,
          ),
        );
        minX = minX < point.x ? minX : point.x;
        minY = minY < point.y ? minY : point.y;
        minZ = minZ < point.z ? minZ : point.z;
        maxX = maxX > point.x ? maxX : point.x;
        maxY = maxY > point.y ? maxY : point.y;
        maxZ = maxZ > point.z ? maxZ : point.z;
      }
    }

    return (Vec3(minX, minY, minZ), Vec3(maxX, maxY, maxZ));
  }

  /// Gets the scene radius (for camera positioning)
  double get radius {
    final (min, max) = boundingBox;
    final center = Vec3(
      (min.x + max.x) / 2,
      (min.y + max.y) / 2,
      (min.z + max.z) / 2,
    );
    final dx = max.x - center.x;
    final dy = max.y - center.y;
    final dz = max.z - center.z;
    return math.sqrt(dx * dx + dy * dy + dz * dz);
  }

  /// Creates a scene with default lighting
  factory Scene3D.withDefaultLighting({
    required List<Node3D> nodes,
    String name = 'scene',
  }) {
    return Scene3D(
      nodes: nodes,
      name: name,
      lighting: LightingConfig.defaultSetup(),
      camera: OrbitCamera.defaultPosition(),
    );
  }

  /// Creates a scene from ECS entities
  factory Scene3D.fromEntities({
    required List<Entity> entities,
    String name = 'scene',
    LightingConfig? lighting,
    Camera3D? camera,
  }) {
    final scene = Scene3D(
      name: name,
      lighting: lighting ?? LightingConfig.defaultSetup(),
      camera: camera ?? OrbitCamera.defaultPosition(),
      entities: entities,
    );
    return scene;
  }
}
