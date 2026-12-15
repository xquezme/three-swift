---
title: Modules
sidebar_label: Modules
description: ThreeSwift target modules, grouped by layer, with links to each module guide and API reference.
sidebar_position: 1
---

ThreeSwift is split into layer-ordered SwiftPM targets. Each module page covers the scope, examples, and platform notes for that target; the API reference lists every public type and member.

| Module | Scope |
|---|---|
| [`ThreeMath`](ThreeMath.md) | Vectors, matrices, colors, and geometry math following the three.js r187 API. |
| [`ThreeCore`](ThreeCore.md) | Core primitives, scene-graph base classes, buffer attributes, render targets, and loader base types. |
| [`ThreeTextures`](ThreeTextures.md) | Texture models and native image, canvas, and video sources. |
| [`ThreeMaterials`](ThreeMaterials.md) | Material models and built-in materials following the three.js r187 API. |
| [`ThreeNodes`](ThreeNodes.md) | Node graph, TSL authoring, and node materials following the three.js r187 node system API. |
| [`ThreeCurves`](ThreeCurves.md) | Curves, paths, and shapes following the three.js r187 API. |
| [`ThreeGeometries`](ThreeGeometries.md) | Buffer geometry and built-in geometry primitives following the three.js r187 API. |
| [`ThreeObjects`](ThreeObjects.md) | Scene graph objects, cameras, lights, instancing, and batching following the three.js r187 API. |
| [`ThreeAnimation`](ThreeAnimation.md) | Keyframe animation, mixers, and property binding following the three.js r187 API. |
| [`ThreeAudio`](ThreeAudio.md) | AVFoundation-backed audio following the three.js r187 audio classes. |
| [`ThreeHelpers`](ThreeHelpers.md) | Scene-graph helpers for axes, grids, bounds, lights, cameras, and skeletons. |
| [`ThreeControls`](ThreeControls.md) | Camera and object interaction controls over platform-neutral pointer events. |
| [`ThreeRenderMetal`](ThreeRenderMetal.md) | Metal renderer, shadow maps, render targets, shaders, and readback. |
| [`ThreePostprocessing`](ThreePostprocessing.md) | Post-processing passes and the effect composer over Metal render targets. |
| [`ThreeLoaders`](ThreeLoaders.md) | Asset loaders for files, textures, audio, geometry, and glTF following the three.js r187 API. |
| [`ThreeExporters`](ThreeExporters.md) | Scene and asset exporters following the three.js r187 add-on API. |
| [`ThreeDSL`](ThreeDSL.md) | Optional result-builder layer for building ThreeSwift scenes. |

Additional targets with public API: `ThreeCodecs`, `ThreeMacros`, `ThreeMacrosPlugin`, `ThreeShaderTranspiler`, `ThreeSnapshotTesting`, and the `ThreeSwift` umbrella product. See the [API reference](../api/index.md) for their generated reference pages.
