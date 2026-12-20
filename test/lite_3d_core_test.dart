import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lite_3d_core/lite_3d_core.dart';

void main() {
  group('GeometryCache', () {
    test('cylinder is generated as a round primitive, not a cuboid', () {
      final cache = GeometryCache();

      expect(cache.cylinder.vertexCount, greaterThan(cache.cube.vertexCount));
      final xs = <double>[];
      final ys = <double>[];
      final zs = <double>[];
      for (var i = 0; i < cache.cylinder.vertexCount; i++) {
        xs.add(cache.cylinder.positions[i * 3]);
        ys.add(cache.cylinder.positions[i * 3 + 1]);
        zs.add(cache.cylinder.positions[i * 3 + 2]);
      }
      expect(xs.reduce((a, b) => a < b ? a : b), closeTo(-0.5, 1e-9));
      expect(xs.reduce((a, b) => a > b ? a : b), closeTo(0.5, 1e-9));
      expect(ys.reduce((a, b) => a < b ? a : b), closeTo(0, 1e-9));
      expect(ys.reduce((a, b) => a > b ? a : b), closeTo(1, 1e-9));
      expect(zs.reduce((a, b) => a < b ? a : b), closeTo(-0.5, 1e-9));
      expect(zs.reduce((a, b) => a > b ? a : b), closeTo(0.5, 1e-9));
    });

    test('all public shared-cache accessors reference one instance', () {
      final cache = GeometryCache(sphereStacks: 8, sphereSlices: 12);
      setSharedGeometryCache(cache);

      expect(GeometryCache.shared, same(cache));
      expect(sharedGeometryCache, same(cache));
    });
  });

  group('Scene3D ECS compatibility', () {
    test('anonymous entity node names are deterministic by insertion order',
        () {
      Entity anonymousEntity() {
        final entity = Entity();
        entity.addComponent(
          MeshComponent(
            mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
          ),
        );
        entity.addComponent(
          const MaterialComponent(
            material: Material3D(baseColor: [1, 1, 1, 1]),
          ),
        );
        return entity;
      }

      final first = Scene3D.fromEntities(
        entities: [anonymousEntity(), anonymousEntity()],
      );
      final second = Scene3D.fromEntities(
        entities: [anonymousEntity(), anonymousEntity()],
      );

      expect(first.nodes.map((node) => node.name), ['entity_0', 'entity_1']);
      expect(
        second.nodes.map((node) => node.name),
        first.nodes.map((node) => node.name),
      );
    });
  });

  group('Node3D transform contract', () {
    final material = Material3D(baseColor: [1, 1, 1, 1]);

    test('applies pivot, non-uniform scale, and quaternion rotation', () {
      final node = Node3D(
        name: 'transformed',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
        translation: const Vec3(3, 0, 0),
        rotation: [0, 0, 0.7071067811865475, 0.7071067811865476],
        scale: const Vec3(2, 1, 1),
        pivot: const Vec3(1, 0, 0),
      );

      final point = node.transformPoint(const Vec3(2, 0, 0));
      expect(point.x, closeTo(4, 1e-9));
      expect(point.y, closeTo(2, 1e-9));
      expect(point.z, closeTo(0, 1e-9));

      final gltfTranslation = node.gltfTranslation;
      expect(gltfTranslation.x, closeTo(4, 1e-9));
      expect(gltfTranslation.y, closeTo(-2, 1e-9));
      expect(gltfTranslation.z, closeTo(0, 1e-9));
    });

    test('scene bounds include scale and rotation', () {
      final node = Node3D(
        name: 'bounds',
        mesh: MeshBuilder.cuboid(sizeX: 2, sizeY: 2, sizeZ: 2),
        material: material,
        translation: const Vec3(3, 0, 0),
        rotation: [0, 0, 0.7071067811865475, 0.7071067811865476],
        scale: const Vec3(-2, 1, 1),
      );
      final (min, max) = Scene3D(nodes: [node]).boundingBox;

      expect(min.x, closeTo(1, 1e-9));
      expect(max.x, closeTo(3, 1e-9));
      expect(min.y, closeTo(-2, 1e-9));
      expect(max.y, closeTo(2, 1e-9));
      expect(min.z, closeTo(-1, 1e-9));
      expect(max.z, closeTo(1, 1e-9));
    });

    test('transform identity includes pivot and uses vector values', () {
      expect(const TransformComponent().isIdentity, isTrue);
      expect(
        const TransformComponent(pivot: Vec3(1, 0, 0)).isIdentity,
        isFalse,
      );
      expect(
        const TransformComponent(position: Vec3(0, 0, 0)).isIdentity,
        isTrue,
      );
      expect(
        const TransformComponent(rotation: [0, 0, 0, -2]).isIdentity,
        isTrue,
      );
      final identityNode = Node3D(
        name: 'identity',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: Material3D(baseColor: [1, 1, 1, 1]),
        rotation: [0, 0, 0, -2],
      );
      expect(identityNode.gltfRotation, isNull);
    });

    test('ECS transform scale and pivot survive scene conversion', () {
      final entity = Entity.create();
      entity.addComponent(
        MeshComponent(
          mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        ),
      );
      entity.addComponent(MaterialComponent(material: material));
      entity.addComponent(
        const TransformComponent(
          position: Vec3(2, 3, 4),
          scale: Vec3(2, 3, 4),
          pivot: Vec3(1, 1, 1),
        ),
      );

      final node = Scene3D.fromEntities(entities: [entity]).nodes.single;
      expect(node.translation, const Vec3(2, 3, 4));
      expect(node.scale, const Vec3(2, 3, 4));
      expect(node.pivot, const Vec3(1, 1, 1));
    });

    test('GLB contains TRS and folds pivot into translation', () {
      final node = Node3D(
        name: 'exported',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
        translation: const Vec3(3, 0, 0),
        rotation: [0, 0, 1.414213562373095, 1.4142135623730951],
        scale: const Vec3(2, 1, 1),
        pivot: const Vec3(1, 0, 0),
      );
      final bytes = GlbWriter.build(Scene3D(nodes: [node]));
      final jsonLength = ByteData.sublistView(bytes).getUint32(
        12,
        Endian.little,
      );
      final json = jsonDecode(
        utf8.decode(bytes.sublist(20, 20 + jsonLength)).trim(),
      ) as Map<String, dynamic>;
      final exportedNode =
          (json['nodes'] as List).single as Map<String, dynamic>;

      expect(exportedNode['translation'][0], closeTo(4, 1e-6));
      expect(exportedNode['translation'][1], closeTo(-2, 1e-6));
      expect(exportedNode['rotation'], isNotNull);
      expect(exportedNode['rotation'][2], closeTo(0.70710678, 1e-6));
      expect(exportedNode['rotation'][3], closeTo(0.70710678, 1e-6));
      expect(exportedNode['scale'], [2, 1, 1]);
    });
  });

  group('Hierarchical Scene3D', () {
    final material = Material3D(baseColor: [1, 1, 1, 1]);

    test('composes child local transform through its parent', () {
      final child = Node3D(
        name: 'child',
        mesh: MeshBuilder.cuboid(sizeX: 2, sizeY: 2, sizeZ: 2),
        material: material,
        translation: const Vec3(2, 0, 0),
      );
      final root = Node3D(
        name: 'root',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
        translation: const Vec3(10, 0, 0),
        children: [child],
      );
      final scene = Scene3D(nodes: [root]);

      expect(scene.nodes, [root]);
      expect(scene.allNodes, [root, child]);
      expect(
        scene.transformPointToWorld(child, Vec3.zero),
        const Vec3(12, 0, 0),
      );
    });

    test('world bounds include descendants and ancestor transforms', () {
      final child = Node3D(
        name: 'child',
        mesh: MeshBuilder.cuboid(sizeX: 2, sizeY: 2, sizeZ: 2),
        material: material,
        translation: const Vec3(2, 0, 0),
      );
      final root = Node3D(
        name: 'root',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
        translation: const Vec3(10, 0, 0),
        children: [child],
      );
      final (min, max) = Scene3D(nodes: [root]).boundingBox;

      expect(min.x, closeTo(1, 1e-9));
      expect(max.x, closeTo(13, 1e-9));
    });

    test('GLB preserves child links and exports local child transforms', () {
      final child = Node3D(
        name: 'child',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
        translation: const Vec3(2, 0, 0),
      );
      final root = Node3D(
        name: 'root',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
        translation: const Vec3(10, 0, 0),
        children: [child],
      );
      final bytes = GlbWriter.build(Scene3D(nodes: [root]));
      final jsonLength = ByteData.sublistView(bytes).getUint32(
        12,
        Endian.little,
      );
      final json = jsonDecode(
        utf8.decode(bytes.sublist(20, 20 + jsonLength)).trim(),
      ) as Map<String, dynamic>;
      final nodes = json['nodes'] as List;

      expect((json['scenes'] as List).single['nodes'], [0]);
      expect((nodes[0] as Map)['children'], [1]);
      expect((nodes[0] as Map)['translation'][0], 10);
      expect((nodes[1] as Map)['translation'][0], 2);
    });

    test('rejects a node instance reused under multiple parents', () {
      final shared = Node3D(
        name: 'shared',
        mesh: MeshBuilder.cuboid(sizeX: 1, sizeY: 1, sizeZ: 1),
        material: material,
      );
      final first = Node3D(
        name: 'first',
        mesh: shared.mesh,
        material: material,
        children: [shared],
      );
      final second = Node3D(
        name: 'second',
        mesh: shared.mesh,
        material: material,
        children: [shared],
      );

      expect(
        () => Scene3D(nodes: [first, second]).allNodes,
        throwsStateError,
      );
    });
  });


  group('Scene lifecycle and transform cache', () {
    final material = Material3D(baseColor: [1, 1, 1, 1]);

    Node3D node(String name, {Vec3 translation = Vec3.zero, List<Node3D> children = const []}) {
      return Node3D(
        name: name,
        mesh: MeshBuilder.cuboid(sizeX: 2, sizeY: 2, sizeZ: 2),
        material: material,
        translation: translation,
        children: children,
      );
    }

    test('reparent preserves node identity and invalidates world caches', () {
      final child = node('child', translation: const Vec3(2, 0, 0));
      final root = node('root', translation: const Vec3(10, 0, 0), children: [child]);
      final scene = Scene3D(nodes: [root]);

      expect(scene.transformPointToWorld(child, Vec3.zero), const Vec3(12, 0, 0));
      final firstRevision = scene.revision;
      final firstBounds = scene.boundingBox;
      expect(firstBounds.$1.x, closeTo(9, 1e-9));
      expect(firstBounds.$2.x, closeTo(13, 1e-9));

      scene.reparent(child, newParent: null);

      expect(scene.revision, greaterThan(firstRevision));
      expect(scene.parentOf(child), isNull);
      expect(scene.nodes, [root, child]);
      expect(scene.transformPointToWorld(child, Vec3.zero), const Vec3(2, 0, 0));
      final detachedBounds = scene.boundingBox;
      expect(detachedBounds.$1.x, closeTo(-1, 1e-9));
      expect(detachedBounds.$2.x, closeTo(11, 1e-9));

      scene.reparent(child, newParent: root);
      expect(scene.parentOf(child), same(root));
      expect(scene.transformPointToWorld(child, Vec3.zero), const Vec3(12, 0, 0));
    });

    test('rejects reparenting that would create a cycle', () {
      final leaf = node('leaf');
      final middle = node('middle', children: [leaf]);
      final root = node('root', children: [middle]);
      final scene = Scene3D(nodes: [root]);

      expect(() => scene.reparent(root, newParent: leaf), throwsStateError);
      expect(scene.parentOf(middle), same(root));
      expect(scene.parentOf(leaf), same(middle));
    });

    test('removes complete subtree and invalidates cached bounds', () {
      final leaf = node('leaf', translation: const Vec3(4, 0, 0));
      final root = node('root', children: [leaf]);
      final scene = Scene3D(nodes: [root]);
      final before = scene.boundingBox;
      final revision = scene.revision;

      expect(scene.removeNode(root), isTrue);
      expect(scene.revision, greaterThan(revision));
      expect(scene.allNodes, isEmpty);
      expect(scene.boundingBox, (Vec3.zero, Vec3.zero));
      expect(scene.removeNode(root), isFalse);
      expect(before.$2.x, greaterThan(0));
    });

    test('GLB reflects reparented hierarchy rather than authored child lists', () {
      final child = node('child');
      final root = node('root', children: [child]);
      final otherRoot = node('other');
      final scene = Scene3D(nodes: [root, otherRoot]);
      scene.reparent(child, newParent: otherRoot);

      final bytes = GlbWriter.build(scene);
      final jsonLength = ByteData.sublistView(bytes).getUint32(12, Endian.little);
      final json = jsonDecode(
        utf8.decode(bytes.sublist(20, 20 + jsonLength)).trim(),
      ) as Map<String, dynamic>;
      final nodes = json['nodes'] as List;
      expect((json['scenes'] as List).single['nodes'], [0, 2]);
      expect((nodes[0] as Map).containsKey('children'), isFalse);
      expect((nodes[2] as Map)['children'], [1]);
    });
  });

}
