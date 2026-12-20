# A8.14 — Hierarchical scene transforms and lifecycle

## Contract
- `Scene3D.nodes` remains the backward-compatible root-node collection.
- `Node3D.children` opts into hierarchy; the default is an empty list, so flat charts incur no hierarchy traversal unless `allNodes` or bounds/export are requested.
- `Scene3D.allNodes` returns a depth-first immutable snapshot and rejects cycles and shared node instances (a node may have only one parent).
- Local transforms compose child first, then each ancestor. Scene bounds are computed in world space.
- GLB export preserves the hierarchy and writes each node's local TRS; glTF consumers perform world composition.
- ECS conversion remains snapshot-based. Later component mutation does not silently alter an already-built scene.

## Deliberate limitations
- Child lists are supplied by callers and are not mutable scene-editing handles. A future lifecycle milestone can add explicit reparenting and dirty propagation without changing this immutable-tree contract.
- Transform composition currently evaluates on demand; no matrix cache or dirty flags are introduced before a renderer update lifecycle exists.
- Flutter/Dart formatting, analyzer, tests, and downstream package integration must run in CI or a Dart-enabled environment; they are not claimed here.
