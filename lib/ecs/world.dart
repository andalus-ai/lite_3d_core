import 'component.dart';
import 'entity.dart';

/// The ECS world that manages all entities.
/// The ECS world that manages all entities.
class World {
  World() : _entities = <EntityId, Entity>{};

  final Map<EntityId, Entity> _entities;
  int _entityCount = 0;

  /// Creates a new entity in this world.
  Entity createEntity() {
    final entity = Entity.create(); // Now uses EntityId.newId() internally
    _entities[entity.id!] = entity;
    _entityCount++;
    return entity;
  }

  /// Destroys an entity and removes it from the world.
  void destroyEntity(EntityId id) {
    _entities.remove(id);
    _entityCount--;
  }

  /// Gets an entity by ID, or null if not found.
  Entity? getEntity(EntityId id) {
    return _entities[id];
  }

  /// Gets all entities in this world.
  Iterable<Entity> get entities => _entities.values;

  /// Gets the number of entities in this world.
  int get entityCount => _entityCount;

  /// Queries entities that have all specified component types.
  Iterable<Entity> query<T extends Component>() {
    return _entities.values.where((e) => e.hasComponent<T>());
  }

  /// Queries entities that have all specified component types (multi-component query).
  Iterable<Entity> queryAll<T1 extends Component, T2 extends Component>() {
    return _entities.values.where(
      (e) => e.hasComponent<T1>() && e.hasComponent<T2>(),
    );
  }

  /// Queries entities that have all specified component types (three-component query).
  Iterable<Entity> queryAll3<
    T1 extends Component,
    T2 extends Component,
    T3 extends Component
  >() {
    return _entities.values.where(
      (e) =>
          e.hasComponent<T1>() && e.hasComponent<T2>() && e.hasComponent<T3>(),
    );
  }

  /// Clears all entities from the world.
  void clear() {
    _entities.clear();
    _entityCount = 0;
  }
}
