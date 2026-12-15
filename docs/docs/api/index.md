---
title: "API Reference"
sidebar_label: "API Reference"
description: "Generated reference for every public type, alias, and member across the ThreeSwift modules."
---

The API reference is generated from public Swift declarations and their documentation comments across the package source directories. Pages are grouped by SwiftPM target; each type page lists the declaration, documentation, paired examples, and public members.

Regenerate with `npm --prefix docs run docs:api` and verify with `npm --prefix docs run docs:api:check`. Never edit files under `docs/docs/api/` by hand.

## Modules

| Module | Public types | Scope |
|---|---|---|
| [`ThreeMath`](ThreeMath/index.md) | 52 | Vectors, matrices, colors, and geometry math following the Three.js API. |
| [`ThreeCore`](ThreeCore/index.md) | 81 | Core primitives, scene-graph base classes, buffer attributes, render targets, and loader base types. |
| [`ThreeTextures`](ThreeTextures/index.md) | 28 | Texture models and native image, canvas, and video sources. |
| [`ThreeMaterials`](ThreeMaterials/index.md) | 39 | Material models and built-in materials following the Three.js API. |
| [`ThreeNodes`](ThreeNodes/index.md) | 148 | Node graph, TSL authoring, and node materials following the Three.js node system API. |
| [`ThreeCurves`](ThreeCurves/index.md) | 37 | Curves, paths, and shapes following the Three.js API. |
| [`ThreeGeometries`](ThreeGeometries/index.md) | 39 | Buffer geometry and built-in geometry primitives following the Three.js API. |
| [`ThreeObjects`](ThreeObjects/index.md) | 58 | Scene graph objects, cameras, lights, instancing, and batching following the Three.js API. |
| [`ThreeAnimation`](ThreeAnimation/index.md) | 28 | Keyframe animation, mixers, and property binding following the Three.js API. |
| [`ThreeAudio`](ThreeAudio/index.md) | 9 | AVFoundation-backed audio following the Three.js audio classes. |
| [`ThreeHelpers`](ThreeHelpers/index.md) | 323 | Scene-graph helpers for axes, grids, bounds, lights, cameras, and skeletons. |
| [`ThreeControls`](ThreeControls/index.md) | 25 | Camera and object interaction controls over platform-neutral pointer events. |
| [`ThreeRenderMetal`](ThreeRenderMetal/index.md) | 53 | Metal renderer, shadow maps, render targets, shaders, and readback. |
| [`ThreeShaderTranspiler`](ThreeShaderTranspiler/index.md) | 47 | GLSL ES 3.00 subset to Metal Shading Language translator. |
| [`ThreePostprocessing`](ThreePostprocessing/index.md) | 109 | Post-processing passes and the effect composer over Metal render targets. |
| [`ThreeLoaders`](ThreeLoaders/index.md) | 245 | Asset loaders for files, textures, audio, geometry, and glTF following the Three.js API. |
| [`ThreeExporters`](ThreeExporters/index.md) | 13 | Scene and asset exporters following the Three.js add-on API. |
| [`ThreeCodecs`](ThreeCodecs/index.md) | 18 | Pure-Swift inflate, zstd, meshopt, KTX2, Draco, and Basis decoders, MikkTSpace, and Potpack. |
| [`ThreeDSL`](ThreeDSL/index.md) | 4 | Optional result-builder layer for building ThreeSwift scenes. |
| [`ThreeSnapshotTesting`](ThreeSnapshotTesting/index.md) | 12 | Bitmap comparator, PNG codec, snapshot store, and Metal snapshot helper. |
| [`ThreeMacros`](ThreeMacros/index.md) | 0 | Compile-time macros such as ThreeFlag, ThreeMemberwiseInit, and ThreeCaseNames. |
| [`ThreeMacrosPlugin`](ThreeMacrosPlugin/index.md) | 5 | Compiler plugin implementation for the ThreeMacros target. |
| [`ThreeSwift`](ThreeSwift/index.md) | 1379 | Umbrella re-exports and built-in Objective-C compatibility facades for the split Swift packages. |

2752 public types across 23 modules.
