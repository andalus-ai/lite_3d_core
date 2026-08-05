# Lite 3D Core

## Compatibility Assessment
* Reusable - Can be used for any 3D application (games, visualization, AR/VR)
* Testable - No chart dependencies, pure 3D engine
* Performance-focused - Optimized for general 3D rendering
* Plugin-ready - Can be extended with custom backends

## Conclusion

1. **Production-ready rendering** with PBR, IBL, and post-processing
2. **Performance optimizations** (instancing, LOD, GPU acceleration)
3. **Advanced features** (physics, audio, custom shaders)
4. **Cross-platform support** (iOS, Android, Web, Desktop)


## Architecture

┌─────────────────────────────────────────────────────────────┐
│                    tenun_3d_core                           │
│              (Chart-specific logic)                        │
│  - Chart compilers (Bar, Pie, Line, Scatter)              │
│  - Layout engines (Cartesian, Polar, Geo, Force)          │
│  - Data binding & interactions                            │
│  - Chart materials (Heatmap, Gradient)                    │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                        3d_core                             │
│          (Lightweight, chart-optimized core)               │
│  - Scene graph (Node3D, Scene3D)                          │
│  - Mesh builders (cuboid, sphere, pieSlice, tubeSegment)  │
│  - Materials (PBR, Unlit, Wireframe)                     │
│  - Camera (Orbit, Perspective)                            │
│  - Lighting (Ambient, Directional, Point, Spot)           │
│  - Animation (Keyframes, Tracks, Clips)                  │
│  - GLB/GLTF export (Direct, optimized)                    │
│  - Geometry cache & instancing support                    │
│  - ECS foundation (World, Entity, Components)             │
└─────────────────────────────────────────────────────────────┘
                              │
            ┌─────────────────┼─────────────────┐
            │                 │                 │
            ▼                 ▼                 ▼
┌───────────────────┐ ┌──────────────┐ ┌──────────────────┐
│  FlutterScene     │ │  Three.js    │ │  WebGPU          │
│  Adapter          │ │  Adapter     │ │  Adapter         │
│  (flutter_scene)  │ │  (Web)       │ │  (Future)        │
└───────────────────┘ └──────────────┘ └──────────────────┘
            │                 │                 │
            ▼                 ▼                 ▼
┌───────────────────┐ ┌──────────────┐ ┌──────────────────┐
│  flutter_scene    │ │   three.js   │ │   WebGPU/        │
│  (Advanced GPU)   │ │  (WebGL)     │ │   Vulkan/Metal   │
└───────────────────┘ └──────────────┘ └──────────────────┘
