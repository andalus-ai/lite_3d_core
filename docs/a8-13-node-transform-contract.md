# A8.13 — Complete node transform contract

**Status:** implementation and regression coverage committed; runtime validation remains pending.

## Canonical transform convention

The engine now uses one local-to-world convention:

1. Subtract the local pivot.
2. Apply component-wise scale.
3. Apply normalized quaternion rotation in glTF [x, y, z, w] order.
4. Add the pivot.
5. Add translation.

In notation:

`world = translation + pivot + rotation(scale(local - pivot))`

A zero pivot and unit scale preserve existing Node3D behavior. Existing constructors remain source-compatible because scale and pivot are optional with identity defaults.

## Implemented

- Added `scale` and `pivot` to `Node3D`.
- Added `Node3D.transformPoint` as the shared point-transform implementation.
- Added `Node3D.gltfTranslation`, which folds the pivot into standard glTF TRS translation. glTF has no native pivot property.
- Preserved ECS scale and pivot when converting `TransformComponent` into scene nodes.
- Updated scene bounds to transform all eight corners of each local mesh AABB, accounting for pivot, non-uniform/negative scale, rotation, and translation.
- Updated GLB node serialization to emit rotation and non-identity scale, and to use pivot-adjusted translation.
- Corrected `TransformComponent.isIdentity` to include pivot and compare quaternion components explicitly.
- Added value equality and hashCode to `Vec3`, so identity checks and scale comparisons work for separately constructed equivalent vectors.
- Updated `AGENTS.md` with the canonical transform contract.

## Regression coverage added

- Pivot + non-uniform scale + quaternion point transformation.
- Pivot folding into GLB translation.
- Scene bounds under rotation and negative non-uniform scale.
- ECS-to-scene preservation of position, scale, and pivot.
- Transform identity with default and non-zero pivots.
- GLB JSON includes translation, rotation, and scale.

## Deliberate limitations / follow-up

- ECS-to-node synchronization is still snapshot-based. This milestone does not introduce a live ECS scene graph or update subscriptions.
- Transform hierarchy / parent-child matrix composition is not introduced; current Node3D transforms are world/scene-level placements.
- Quaternion validation and a first-class immutable quaternion type should be considered before exposing a broader authoring API. Existing public List<double> quaternion compatibility is retained.
- Mesh normal transformation remains the renderer's responsibility for node-level TRS, as in glTF.
- Runtime formatting, analyzer, Flutter tests, and cross-package Tenun integration have not been run in this environment.

## Next milestone: A8.14

Establish hierarchical scene transforms and lifecycle semantics: parent/child relationships, local versus world transforms, stable node identity, ECS snapshot/update policy, and recursive world bounds. Keep the current flat Node3D and chart-generated scene path as the lightweight default; hierarchy should be optional.
