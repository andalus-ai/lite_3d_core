# A8.15 — Scene lifecycle and transform cache

## Scene-owned topology
- Node3D remains immutable. Its `children` list seeds the hierarchy when a Scene3D is constructed or a subtree is added.
- Scene3D owns the current mutable topology through `childrenOf` and `parentOf`; do not mutate Node3D.children after indexing.
- `reparent(node, newParent: null)` moves a node to the root list. Reparenting under another node preserves the node instance and all descendant identities.
- `removeNode(node)` removes the node and its entire subtree. The operation returns false when the node is not in the scene.
- Cycles, multiple parents, self-parenting, and unknown nodes are rejected.

## Derived data
- `revision` increases after successful topology changes.
- Ancestor chains are cached per node for repeated world-point queries.
- Scene bounds are cached for the current revision.
- Reparenting/removal clears both caches. Node transforms are immutable, so topology revision is currently sufficient.
- GLB export reads current scene-owned adjacency, not the original Node3D.children lists.

## Lifecycle boundaries
- Scene object identity is the stable identity for the lifetime of one Scene3D. It is not a persistent cross-session identifier.
- ECS-to-scene conversion remains a snapshot. Scene topology changes do not write back to ECS.
- Mutable transform editing, transform-level dirty propagation, renderer synchronization, and cross-package integration are intentionally deferred until an explicit update/renderer lifecycle exists.

## Validation status
- Regression tests added for reparenting, cycle rejection, subtree removal, cache invalidation, and current-topology GLB export.
- Flutter/Dart format, analyzer, and tests have not been run in this environment.
