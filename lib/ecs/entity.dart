import 'component.dart';

/// An entity in the ECS system.
///
/// Entities are lightweight identifiers that derive their behavior
/// and data from attached components.
class Entity {
  Entity({required this.id}) : _components = <Type, Component>{};

  final EntityId id;
  final Map<Type, Component> _components;

  /// Adds or replaces a component on this entity.
  void addComponent<T extends Component>(T component) {
    _components[T] = component;
  }

  /// Removes a component from this entity.
  void removeComponent<T extends Component>() {
    _components.remove(T);
  }

  /// Gets a component of type T, or null if not present.
  T? getComponent<T extends Component>() {
    return _components[T] as T?;
  }

  /// Checks if this entity has a component of type T.
  bool hasComponent<T extends Component>() {
    return _components.containsKey(T);
  }

  /// Gets all components attached to this entity.
  Iterable<Component> get components => _components.values;

  /// Gets all component types attached to this entity.
  Iterable<Type> get componentTypes => _components.keys;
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
