---
title: Modules
sidebar_label: Modules
description: SwiftPM module targets in ThreeSwift.
sidebar_position: 1
---

Each module is a SwiftPM library target. Import one module for a small dependency set, or import `ThreeSwift` for all stable modules.

| Target | Use | Depends on |
| --- | --- | --- |
| `ThreeMath` | Vectors, matrices, quaternions, colors, bounds, rays, curve math, `MathUtils` | — |
| `ThreeMacros` | Compile-time macros such as `@ThreeFlag` | swift-syntax in the plugin only |
| `ThreeCore` | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types | ThreeMath, ThreeMacros |
| `ThreeTextures` | `Texture` types and image sources | ThreeCore |
| `ThreeMaterials` | `Material` and built-in materials | ThreeCore, ThreeTextures |
| `ThreeNodes` | Node material graph and TSL-style authoring | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries |
| `ThreeCurves` | Curves, paths, shapes | ThreeMath |
| `ThreeGeometries` | `BufferGeometry`, built-in geometries, earcut, shape utilities | ThreeCore, ThreeMath, ThreeCurves |
| `ThreeObjects` | Meshes, lines, points, sprites, cameras, lights, scenes, helpers | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries |
| `ThreeAnimation` | Keyframe tracks, mixers, property binding | ThreeObjects |
| `ThreeAudio` | AVFoundation audio | ThreeObjects |
| `ThreeRenderMetal` | Metal renderer, MSL shader library, shadow maps, render targets, PMREM | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes |
| `ThreeShaderTranspiler` | GLSL ES 3.00 subset to MSL translator | — |
| `ThreeRenderNodeMetal` | Node renderer lowered to Metal | ThreeRenderMetal, ThreeNodes |
| `ThreeCodecs` | Inflate, zstd, Meshopt, KTX2, Draco, Basis decoders, MikkTSpace, Potpack | — |
| `ThreeLoaders` | File and format loaders | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs |
| `ThreeExporters` | Exporters | ThreeObjects, ThreeGeometries |
| `ThreeControls` | Orbit, transform, and other controls over pointer events | ThreeCore, ThreeObjects |
| `ThreePostprocessing` | Effect composer and passes | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler |
| `ThreeDSL` | Optional result-builder scene builder | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures |
| `ThreeSnapshotTesting` | Bitmap comparator, PNG codec, snapshot store, Metal snapshot helper | — |
| `ThreeSwift` | Umbrella re-exports, migration typealiases | All stable targets |
| `ThreeObjC` | Objective-C facade for scenes, geometry, materials, lights, Metal host, offscreen rendering | ThreeSwift |

Each module page lists the public types and main limits. The API reference lists all public declarations.
