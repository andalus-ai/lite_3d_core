/// Generic 3D Engine Core
///
/// This package provides the foundational 3D rendering infrastructure:
/// - Scene graph (Node3D, Scene3D)
/// - Mesh generation (MeshBuilder)
/// - Materials (Material3D, PBR, Unlit)
/// - Lighting (Directional, Point, Spot, Ambient)
/// - Camera (Orbit, Perspective, Orthographic)
/// - Animation (Keyframes, Tracks, Clips, Player)
/// - GLTF/GLB export
/// - ECS (Entity Component System)
/// - Geometry operations
/// - Texture support
/// - Post-processing
library;

// Core scene graph
export 'scene/node_3d.dart';
export 'scene/scene_3d.dart';
export 'scene/vec_3d.dart';
export 'scene/mesh_data.dart';
export 'scene/mesh_builder.dart';
export 'scene/material_3d.dart';
export 'scene/texture.dart';
export 'scene/bound.dart';
export 'scene/environment.dart';

// Camera
export 'camera/camera_spec.dart';
/* export 'camera/orbit_camera.dart';
export 'camera/perspective_camera.dart';
export 'camera/orthographic_camera.dart'; */

// Lighting
export 'lighting/light.dart';
//export 'lighting/directional_light.dart';
export 'lighting/point_light.dart';
export 'lighting/spot_light.dart';
export 'lighting/ambient_light.dart';
export 'lighting/lighting_config.dart';

// Animation
export 'animation/animation_clip.dart';
export 'animation/animation_track.dart';
export 'animation/animation_player.dart';
export 'animation/keyframe.dart';
export 'animation/interpolator.dart';
export 'animation/interpolator/bezier_interpolator.dart';
export 'animation/interpolator/linear_interpolator.dart';
export 'animation/interpolator/slerp_interpolator.dart';
/* export 'animation/skeleton.dart';
export 'animation/blend_tree.dart';
export 'animation/state_machine.dart'; */

// GLTF/GLB
export 'gltf/glb_writer.dart';
/* export 'gltf/glb_reader.dart';
export 'gltf/extensions.dart'; */

// ECS
export 'ecs/component.dart';
export 'ecs/entity.dart';
export 'ecs/world.dart';
export 'ecs/component/animation_component.dart';
export 'ecs/component/transform_component.dart';
export 'ecs/component/mesh_component.dart';
export 'ecs/component/material_component.dart';
export 'ecs/component/visibility_component.dart';
export 'ecs/component/selectable_component.dart';
export 'ecs/component/bound_component.dart';
export 'ecs/component/tag_component.dart';
//export 'ecs/component/lighting_component.dart';

// Geometry
//export 'geometry/geometry_ops.dart';
export 'geometry/geometry_cache.dart';

// Particles
/* export 'particles/particle_system.dart';
export 'particles/particle_emitter.dart';
 */
// Effects
/* export 'effects/post_processing.dart';
export 'effects/bloom_effect.dart';
export 'effects/tone_mapping.dart';
 */
// Serialization
//export 'serialization/scene_serializer.dart';

// Backends
export 'backend/renderer_backend.dart';
