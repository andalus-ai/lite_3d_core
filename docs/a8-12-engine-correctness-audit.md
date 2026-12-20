# A8.12 — Engine correctness audit

**Status:** source audit plus narrowly scoped correctness fixes. Runtime validation has not been run in this environment.

## Scope inspected
- Package metadata, README, changelog, public entrypoint.
- Scene graph and ECS conversion.
- Mesh builders and geometry cache.
- Transform component and node representation.
- Renderer backend contracts.
- Existing test suite.

## Fixed in this milestone

### 1. Cylinder cache returned a cuboid
`GeometryCache._initialize()` constructed `_cylinder` with `MeshBuilder.cuboid`. It now uses the existing full-circle `MeshBuilder.pieSlice` primitive with a unit-height, unit-diameter cylinder. A regression test checks its bounds and distinguishes its tessellation from the cube.

### 2. Two independent shared-cache instances
`GeometryCache.shared` and `sharedGeometryCache` previously used separate static storage. They now resolve through one package-level instance; `setSharedGeometryCache` updates the same instance returned by both accessors. A regression test covers identity.

### 3. Nondeterministic anonymous ECS node names
The scene conversion fallback included wall-clock microseconds. It now uses the scene's current node count, producing stable insertion-order names for anonymous renderable entities. A regression test verifies repeatable names across independently constructed scenes.

## Additional findings — not silently changed

| Area | Finding | Recommended follow-up |
|---|---|---|
| ECS transform fidelity | `TransformComponent` carries position, quaternion rotation, scale, and pivot. `Scene3D` conversion copies position and rotation only; `Node3D` has no scale or pivot representation. | Define a complete transform contract and migrate exporters/consumers together. |
| Scene bounds | `Scene3D.boundingBox` offsets local mesh bounds by translation only. It does not account for node rotation (or scale, which is not represented on `Node3D`). | Add a shared matrix/TRS bounds implementation and tests for rotated and non-uniformly scaled meshes. |
| ECS synchronization | Entity-to-node conversion creates a snapshot. Later component edits do not update the corresponding node; repeated synchronization can also duplicate nodes. | Decide whether Scene3D owns immutable snapshots or a live ECS view; avoid an implicit mixed model. |
| Entity ID allocation | `EntityId.fromValue` does not advance or reserve the auto-ID counter. Deserializing an ID and then calling `newId` can produce a collision. | Introduce allocator reservation / explicit ID ownership and serialization tests. |
| Backend contract | `GLTFBackend`, Three.js, Filament, Babylon, and WebGPU implementations currently throw `UnimplementedError`; `FlutterBackend` returns a configuration map rather than a renderer. | Mark these as planned/adapters explicitly; implement GLTF by delegating to the existing writer only after API and error contracts are agreed. |
| Public API | The entrypoint comments out exports for several existing camera, animation, GLTF, geometry, particle, and effects modules. | Review each module's stability and dependencies, then export deliberately through grouped entrypoints. |
| Package metadata | `pubspec.yaml` says 0.1.0 while `CHANGELOG.md` begins with 0.1.1. | Align the version and changelog as part of a release, not an audit-only patch. |
| Documentation claims | README's conclusion describes production-ready PBR, IBL, post-processing, GPU acceleration, physics, audio, and cross-platform support more broadly than the inspected implementation/backend contract demonstrates. | Split implemented, experimental, and planned capabilities; avoid production-readiness claims without platform evidence. |
| Custom geometry cache | The custom mesh map has no capacity or eviction policy. | Keep caller-managed semantics explicit for now; design a configurable bounded policy only with measured workloads and memory budgets. |

## Validation status

- Added focused regression tests for the three fixes above.
- Existing test file was empty before this milestone.
- Flutter/Dart format, analyzer, and test commands were not run; no SDK execution evidence is available from this repository session.
- No cross-package integration test was run against `tenun_3d_core` or `tenun_3d`.

## Next milestone: A8.13

Define and implement a complete transform contract across `TransformComponent`, `Node3D`, scene bounds, and GLB export. Preserve compatibility for existing chart-generated nodes, and add tests for translation, quaternion rotation, non-uniform scale, pivot behavior, and bounds. This should precede broader renderer/backend work.
