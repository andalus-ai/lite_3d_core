/// Entity Component System (ECS) foundation for tenun_3d_core.
///
/// Flexible component-based
/// architecture, allowing extensibility without continuously expanding
/// a single class. Charts and compilers work with entities that can have
/// any combination of components.
library;

/// Marker interface for all ECS components.
abstract class Component {
  const Component();
}
