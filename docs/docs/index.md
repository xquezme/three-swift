---
title: Overview
sidebar_label: Overview
description: ThreeSwift is a Swift port of Three.js for Apple platforms. It uses Metal as the only renderer.
sidebar_position: 1
---
ThreeSwift is a Swift port of Three.js for Apple platforms. It uses Metal as the only rendering engine. The public Three.js API is the specification. Class names, property names, defaults, mutability, and behavior follow Three.js. Math uses Float32 simd types. Scene objects use the main actor.

## API layers

The API has three layers:

1. **Three.js API:** class names and behavior from Three.js. The port builds on this layer.
2. **Swift extensions:** labeled overloads, `+=` and `-=` operators, `Codable` math, and simd interop. They do not change the Three.js API.
3. **ThreeDSL:** an optional result-builder product such as `Scene { Group { Mesh(...) } }`. It builds on the Three.js API.

## Modules

| Target | Depends on | Scope |
|---|---|---|
| `ThreeMath` | — | Vectors, matrices, quaternions, colors, bounds, rays, curve math, `MathUtils` |
| `ThreeMacros` / `ThreeMacrosPlugin` | swift-syntax (plugin only) | Compile-time macros such as `@ThreeFlag` |
| `ThreeCore` | ThreeMath, ThreeMacros | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types |
| `ThreeTextures` | ThreeCore | `Texture` types and image sources |
| `ThreeMaterials` | ThreeCore, ThreeTextures | `Material` and built-in materials |
| `ThreeNodes` | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries | Node material graph and TSL-style authoring |
| `ThreeCurves` | ThreeMath | Curves, paths, shapes |
| `ThreeGeometries` | ThreeCore, ThreeMath, ThreeCurves | `BufferGeometry`, built-in geometries, earcut, shape utilities |
| `ThreeObjects` | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries | Meshes, lines, points, sprites, cameras, lights, scenes, helpers |
| `ThreeAnimation` | ThreeObjects | Keyframe tracks, mixers, property binding |
| `ThreeAudio` | ThreeObjects | AVFoundation audio |
| `ThreeRenderMetal` | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes | Metal renderer, MSL shader library, shadow maps, render targets, PMREM |
| `ThreeShaderTranspiler` | — | GLSL ES 3.00 subset to MSL translator |
| `ThreeRenderNodeMetal` | ThreeRenderMetal, ThreeNodes | Node renderer lowered to Metal |
| `ThreeCodecs` | — | Inflate, zstd, Meshopt, KTX2, Draco, Basis decoders, MikkTSpace, Potpack |
| `ThreeLoaders` | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs | File and format loaders |
| `ThreeExporters` | ThreeObjects, ThreeGeometries | Exporters |
| `ThreeControls` | ThreeCore, ThreeObjects | Orbit, transform, and other controls over pointer events |
| `ThreePostprocessing` | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler | Effect composer and passes |
| `ThreeDSL` | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures | Optional result-builder scene builder |
| `ThreeSnapshotTesting` | — | Bitmap comparator, PNG codec, snapshot store, Metal snapshot helper |
| `ThreeSwift` | All stable targets | Umbrella re-exports and migration typealiases |
| `ThreeObjC` | ThreeSwift | Objective-C facade for scenes, geometry, materials, lights, a Metal host, and offscreen rendering |

## Guides

- [Getting Started](guides/getting-started.md): requirements, SwiftPM installation, a first scene, and the main-actor rule.
- [Migration Guide](guides/migration-guide.md): steps to translate Three.js code to ThreeSwift.
- [Architecture](guides/architecture.md): module graph, dependency rules, concurrency, Metal renderer, and docs.
