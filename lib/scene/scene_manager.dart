import 'scene_3d.dart';

/// Scene manager for handling multiple scenes and transitions
class SceneManager {
  final Map<String, Scene3D> _scenes = {};
  String? _activeScene;

  /// Registers a scene
  void registerScene(String name, Scene3D scene) {
    _scenes[name] = scene;
  }

  /// Unregisters a scene
  void unregisterScene(String name) {
    _scenes.remove(name);
    if (_activeScene == name) {
      _activeScene = null;
    }
  }

  /// Activates a scene
  void activateScene(String name) {
    if (!_scenes.containsKey(name)) {
      throw StateError('Scene "$name" not registered');
    }
    _activeScene = name;
  }

  /// Gets the active scene
  Scene3D? get activeScene {
    if (_activeScene == null) return null;
    return _scenes[_activeScene];
  }

  /// Gets a scene by name
  Scene3D? getScene(String name) => _scenes[name];

  /// Gets all scene names
  Iterable<String> get sceneNames => _scenes.keys;

  /// Clears all scenes
  void clear() {
    _scenes.clear();
    _activeScene = null;
  }
}
