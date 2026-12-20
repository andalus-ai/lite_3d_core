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
      if (!visiting.add(node)) {
        throw StateError('Scene graph cycle detected at ${node.name}');
      }
      if (!visited.add(node)) {
        throw StateError('Node has multiple parents: ${node.name}');
      }
      _parentByNode[node] = parent;
      _childrenByNode[node] = List<Node3D>.from(node.children);
      for (final child in node.children) {
        visit(child, node);
      }
      visiting.remove(node);
    }
    for (final root in _nodes) {
      visit(root, null);
    }
  }

  /// Gets the scene root nodes (backward compatible).
  List<Node3D> get nodes => List.unmodifiable(_nodes);

  /// Returns the depth-first node list, including descendants.
  List<Node3D> get allNodes {
    final result = <Node3D>[];
    void visit(Node3D node) {
      result.add(node);
      for (final child in childrenOf(node)) {
        visit(child);
      }
    }
    for (final root in _nodes) {
      visit(root);
    }
    return List.unmodifiable(result);
  }

  List<Node3D> childrenOf(Node3D node) {
    _requireMember(node);
    return List.unmodifiable(_childrenByNode[node] ?? const <Node3D>[]);
  }

  Node3D? parentOf(Node3D node) {
    _requireMember(node);
    return _parentByNode[node];
  }

  void _requireMember(Node3D node) {
    if (!_parentByNode.containsKey(node)) {
      throw ArgumentError('Node is not part of this scene');
    }
  }

  List<Node3D> _ancestorsOf(Node3D node) {
    _requireMember(node);
    return _ancestorCache.putIfAbsent(node, () {
      final result = <Node3D>[];
      var parent = _parentByNode[node];
      while (parent != null) {
        result.add(parent);
        parent = _parentByNode[parent];
      }
      return List.unmodifiable(result);
    });
  }

  Vec3 transformPointToWorld(Node3D node, Vec3 point) {
    var transformed = node.transformPoint(point);
    for (final parent in _ancestorsOf(node)) {
      transformed = parent.transformPoint(transformed);
    }
    return transformed;
  }

  /// Adds a node and its authored subtree as a new scene root.
  void addNode(Node3D node) {
    if (_parentByNode.containsKey(node)) {
      throw ArgumentError('Node is already in this scene');
    }
    _registerSubtree(node, null, <Node3D>{}, <Node3D>{});
    _nodes.add(node);
    _invalidateDerivedData();
  }

  void _registerSubtree(
    Node3D node,
    Node3D? parent,
    Set<Node3D> visiting,
    Set<Node3D> visited,
  ) {
    final ordered = <(Node3D, Node3D?)>[];
    void validate(Node3D current, Node3D? currentParent) {
      if (!visiting.add(current)) {
        throw StateError('Scene graph cycle detected at ${current.name}');
      }
      if (!visited.add(current) || _parentByNode.containsKey(current)) {
        throw StateError('Node has multiple parents: ${current.name}');
      }
      ordered.add((current, currentParent));
      for (final child in current.children) {
        validate(child, current);
      }
      visiting.remove(current);
    }
    validate(node, parent);
    for (final entry in ordered) {
      _parentByNode[entry.$1] = entry.$2;
      _childrenByNode[entry.$1] = List<Node3D>.from(entry.$1.children);
    }
  }

  /// Moves a node under a parent, or to the root when newParent is null.
  void reparent(Node3D node, {Node3D? newParent}) {
    _requireMember(node);
    if (newParent != null) {
      _requireMember(newParent);
      if (identical(node, newParent)) {
        throw ArgumentError('A node cannot parent itself');
      }
      var ancestor = newParent;
      while (ancestor != null) {
        if (identical(ancestor, node)) {
          throw StateError('Reparenting would create a cycle');
        }
        ancestor = _parentByNode[ancestor];
      }
    }
    final oldParent = _parentByNode[node];
    if (identical(oldParent, newParent)) return;
    if (oldParent == null) {
      _nodes.remove(node);
    } else {
      _childrenByNode[oldParent]!.remove(node);
    }
    _parentByNode[node] = newParent;
    if (newParent == null) {
      _nodes.add(node);
    } else {
      _childrenByNode[newParent]!.add(node);
    }
    _invalidateDerivedData();
  }

  /// Removes a node and its complete descendant subtree.
  bool removeNode(Node3D node) {
    if (!_parentByNode.containsKey(node)) return false;
    final parent = _parentByNode[node];
    if (parent == null) {
      _nodes.remove(node);
    } else {
      _childrenByNode[parent]!.remove(node);
    }
    void removeSubtree(Node3D current) {
      final children = List<Node3D>.from(_childrenByNode[current] ?? const <Node3D>[]);
      for (final child in children) {
        removeSubtree(child);
      }
      _childrenByNode.remove(current);
      _parentByNode.remove(current);
    }
    removeSubtree(node);
    _invalidateDerivedData();
    return true;
  }

  /// Gets all entities (new ECS approach)
  List<Entity> get entities => List.unmodifiable(_entities);

  /// Gets all meshes in the scene
  List<MeshData> get meshes => allNodes.map((n) => n.mesh).toList();

  /// Gets all materials in the scene
  List<Material3D> get materials => allNodes.map((n) => n.material).toList();

  /// Adds multiple nodes as scene roots.
  void addNodes(List<Node3D> nodes) {
    for (final node in nodes) { addNode(node); }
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
      addNode(node);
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
    final cached = _boundsCache;
    if (cached != null) return cached;
    if (_nodes.isEmpty) return _boundsCache = (Vec3.zero, Vec3.zero);

    var minX = double.infinity, minY = double.infinity, minZ = double.infinity;
    var maxX = double.negativeInfinity,
        maxY = double.negativeInfinity,
        maxZ = double.negativeInfinity;

    for (final node in allNodes) {
      final (localMin, localMax) = GeometryOps.boundingBox(node.mesh);
      for (var corner = 0; corner < 8; corner++) {
        final point = transformPointToWorld(
          node,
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

    return _boundsCache = (Vec3(minX, minY, minZ), Vec3(maxX, maxY, maxZ));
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
