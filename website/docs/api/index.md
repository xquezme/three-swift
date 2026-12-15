---
title: "API Reference"
sidebar_label: "API Reference"
description: "Generated reference for every public type, alias, and member across the ThreeSwift modules."
---

The API reference is generated from public Swift declarations and their documentation comments across `Sources/`. Pages are grouped by SwiftPM target; each type page lists the declaration, documentation, paired examples, and public members.

Regenerate with `npm --prefix website run docs:api` and verify with `npm --prefix website run docs:api:check`. Never edit files under `website/docs/api/` by hand.

## Modules

| Module | Public types | Scope |
|---|---|---|
| [`ThreeMath`](ThreeMath/index.md) | 43 | Vectors, matrices, colors, and geometry math following the three.js r187 API. |
| [`ThreeCore`](ThreeCore/index.md) | 47 | Core primitives, scene-graph base classes, buffer attributes, render targets, and loader base types. |
| [`ThreeTextures`](ThreeTextures/index.md) | 27 | Texture models and native image, canvas, and video sources. |
| [`ThreeMaterials`](ThreeMaterials/index.md) | 33 | Material models and built-in materials following the three.js r187 API. |
| [`ThreeNodes`](ThreeNodes/index.md) | 78 | Node graph, TSL authoring, and node materials following the three.js r187 node system API. |
| [`ThreeCurves`](ThreeCurves/index.md) | 19 | Curves, paths, and shapes following the three.js r187 API. |
| [`ThreeGeometries`](ThreeGeometries/index.md) | 29 | Buffer geometry and built-in geometry primitives following the three.js r187 API. |
| [`ThreeObjects`](ThreeObjects/index.md) | 40 | Scene graph objects, cameras, lights, instancing, and batching following the three.js r187 API. |
| [`ThreeAnimation`](ThreeAnimation/index.md) | 23 | Keyframe animation, mixers, and property binding following the three.js r187 API. |
| [`ThreeAudio`](ThreeAudio/index.md) | 9 | AVFoundation-backed audio following the three.js r187 audio classes. |
| [`ThreeHelpers`](ThreeHelpers/index.md) | 13 | Scene-graph helpers for axes, grids, bounds, lights, cameras, and skeletons. |
| [`ThreeControls`](ThreeControls/index.md) | 19 | Camera and object interaction controls over platform-neutral pointer events. |
| [`ThreeRenderMetal`](ThreeRenderMetal/index.md) | 39 | Metal renderer, shadow maps, render targets, shaders, and readback. |
| [`ThreeShaderTranspiler`](ThreeShaderTranspiler/index.md) | 9 | GLSL ES 3.00 subset to Metal Shading Language translator. |
| [`ThreePostprocessing`](ThreePostprocessing/index.md) | 42 | Post-processing passes and the effect composer over Metal render targets. |
| [`ThreeLoaders`](ThreeLoaders/index.md) | 55 | Asset loaders for files, textures, audio, geometry, and glTF following the three.js r187 API. |
| [`ThreeExporters`](ThreeExporters/index.md) | 13 | Scene and asset exporters following the three.js r187 add-on API. |
| [`ThreeCodecs`](ThreeCodecs/index.md) | 14 | Pure-Swift inflate, zstd, meshopt, KTX2, Draco, and Basis decoders, MikkTSpace, and Potpack. |
| [`ThreeDSL`](ThreeDSL/index.md) | 4 | Optional result-builder layer for building ThreeSwift scenes. |
| [`ThreeSnapshotTesting`](ThreeSnapshotTesting/index.md) | 13 | In-house bitmap comparator, PNG codec, snapshot store, and Metal snapshot helper. |
| [`ThreeMacros`](ThreeMacros/index.md) | 0 | Compile-time macros such as ThreeFlag. |
| [`ThreeMacrosPlugin`](ThreeMacrosPlugin/index.md) | 1 | Compiler plugin implementation for the ThreeMacros target. |
| [`ThreeSwift`](ThreeSwift/index.md) | 1 | Umbrella re-exports and migration type aliases. |

571 public types across 23 modules.
