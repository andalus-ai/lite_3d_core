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
}
