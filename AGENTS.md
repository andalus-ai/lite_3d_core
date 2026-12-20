# Agent guidance

## Scope and ownership
- Keep this package a reusable, chart-agnostic 3D engine foundation.
- Keep chart compilation, chart data binding, chart-specific layouts, and chart interactions in `tenun_3d_core`; keep Flutter chart widgets/viewer integration in `tenun_3d`.
- Prefer generic engine primitives here: scene graph, ECS, geometry, materials, cameras, lighting, animation, serialization, and renderer contracts.
- Do not add chart-domain concepts or duplicate functionality already owned by downstream Tenun packages.

## Correctness and compatibility
- Preserve existing public APIs unless a migration is explicitly planned and documented.
- Treat scene determinism, geometry winding/normals, bounds, transform semantics, and cache identity as correctness contracts.
- Keep one transform convention across ECS, scene nodes, bounds, and exporters: local scale, then quaternion rotation around the local pivot, then translation.
- glTF has no pivot field; exporters must fold pivot into translation without changing the transformed geometry.
- Scene bounds must account for the full node transform, including negative/non-uniform scale and rotation.
- Avoid wall-clock values and other nondeterministic inputs in generated scene identifiers.
- Shared cache accessors must resolve to one instance; custom cache lifetime and eviction must be explicit.
- Distinguish implemented backends from placeholders in API docs and README claims. Never advertise a backend as functional solely because a class exists.

## Validation
- Add focused tests for every bug fix, including boundary and compatibility behavior.
- Run `dart format`, `flutter analyze`, and `flutter test` when a Flutter/Dart SDK is available.
- Do not claim validation passed unless the commands actually ran; record unavailable tooling as a limitation.
- For downstream integration changes, validate `lite_3d_core`, `tenun_3d_core`, and `tenun_3d` together.


## Scene hierarchy and lifecycle
- Flat scenes remain the default: nodes have no children unless hierarchy is explicitly supplied.
- A scene graph is a tree. Do not create cycles or reuse one Node3D instance under multiple parents.
- Node transforms are local to their parent; world transforms compose child-to-parent.
- Scene3D.allNodes is a depth-first snapshot; scene.nodes continues to mean root nodes.
- ECS-to-Node3D conversion is a one-time snapshot at Scene3D construction/addEntity time. Mutating ECS components later does not live-update the scene; rebuild or explicitly re-add through a future synchronization API.
- Bounds and GLB export must include descendants while preserving local transforms and parent-child relationships.
