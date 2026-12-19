import 'component.dart';
import 'component/tag_component.dart';

/// An entity in the ECS system.
///
/// Entities are lightweight identifiers that derive their behavior
/// and data from attached components.
/// An entity in the ECS system
class Entity {
  Entity({this.id}) : _components = <Type, Component>{};

  final EntityId? id;
  final Map<Type, Component> _components;

  /// Creates a new entity with auto-generated ID
  factory Entity.create() {
    return Entity(id: EntityId.newId());
  }

  /// Adds or replaces a component on this entity
  void addComponent<T extends Component>(T component) {
    _components[T] = component;
  }

  /// Removes a component from this entity
  void removeComponent<T extends Component>() {
    _components.remove(T);
  }

  /// Gets a component of type T, or null if not present
  T? getComponent<T extends Component>() {
    return _components[T] as T?;
  }

  /// Checks if this entity has a component of type T
  bool hasComponent<T extends Component>() {
    return _components.containsKey(T);
  }

  /// Gets all components attached to this entity
  Iterable<Component> get components => _components.values;

  /// Gets all component types attached to this entity
  Iterable<Type> get componentTypes => _components.keys;

  /// Gets a tag from TagComponent if present
  String? get tag {
    final tagComp = getComponent<TagComponent>();
    return tagComp?.tag;
  }

  /// Checks if entity has a specific tag
  bool hasTag(String tag) {
    final tagComp = getComponent<TagComponent>();
    return tagComp?.tag == tag;
  }

  @override
  String toString() => 'Entity(id: $id, components: ${_components.keys})';
}

/// Unique identifier for an entity.
class EntityId {
  const EntityId._(this._value);

  final int _value;

  static int _nextId = 0;

  /// Creates a new unique entity ID.
  factory EntityId.newId() {
    return EntityId._(_nextId++);
  }

  /// Creates an entity ID from an existing value (for deserialization).
  factory EntityId.fromValue(int value) {
    return EntityId._(value);
  }

  int get value => _value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntityId &&
          runtimeType == other.runtimeType &&
          _value == other._value;

  @override
  int get hashCode => _value.hashCode;

  @override
  String toString() => 'EntityId($_value)';
}
