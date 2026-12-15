---
title: Overview
sidebar_label: Overview
description: ThreeSwift is a pure-Swift port of three.js r187 for Apple platforms with first-class iOS and macOS support and Metal as its only rendering engine.
sidebar_position: 1
---
ThreeSwift is a pure-Swift port of three.js r187 for Apple platforms, with iOS and macOS as first-class supported platforms and Metal as its only rendering engine. The public three.js r187 API is the behavioral specification: class names, property names, defaults, mutability, and observable behavior follow three.js, while math uses Float32 simd types and mutable scene objects are main-actor isolated.

> Status: pre-alpha. The full module set and the `ThreeSwift` umbrella product are available, including the node graph and TSL surface, postprocessing passes, instanced and batched rendering, tone mapping, PMREM environments, and the remaining loaders and exporters.

The API is organized in three layers:

1. **Translation surface:** class-for-class three.js r187 names and behavior. This is what the port is built on.
2. **Swift extensions:** additive conveniences such as labeled overloads, `+=`/`-=` operators, `Codable` math, and simd interop. They never change the translation surface.
3. **ThreeDSL:** an optional result-builder product (`Scene { Group { Mesh(...) } }`) built on top of the translation surface.

## Modules

| Target | Depends on | Scope | Status |
|---|---|---|---|
| `ThreeMath` | — | vectors, matrices, quaternions, colors, bounds, rays, curves math, `MathUtils` | available |
| `ThreeMacros` / `ThreeMacrosPlugin` | swift-syntax (plugin only) | compile-time macros such as `@ThreeFlag` | available |
| `ThreeCore` | ThreeMath, ThreeMacros | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types | available |
| `ThreeTextures` | ThreeCore | `Texture` family and image sources | available |
| `ThreeMaterials` | ThreeCore, ThreeTextures | `Material` and built-in materials | available |
| `ThreeNodes` | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries | node material graph and TSL-style authoring | available |
| `ThreeCurves` | ThreeMath | curves, paths, shapes | available |
| `ThreeGeometries` | ThreeCore, ThreeMath, ThreeCurves | `BufferGeometry`, built-in geometries, earcut and shape utilities | available |
| `ThreeObjects` | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries | meshes, lines, points, sprites, cameras, lights, scenes, helpers | available |
| `ThreeAnimation` | ThreeObjects | keyframe tracks, mixers, property binding | available |
| `ThreeAudio` | ThreeObjects | AVFoundation-backed audio | available |
| `ThreeRenderMetal` | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes | Metal renderer, MSL shader library, shadow maps, render targets, PMREM | available |
| `ThreeShaderTranspiler` | — | GLSL ES 3.00 subset to MSL translator | available |
| `ThreeRenderNodeMetal` | ThreeRenderMetal, ThreeNodes | node renderer lowered to Metal | represented by ThreeNodes |
| `ThreeCodecs` | — | pure-Swift inflate, zstd, meshopt, KTX2, Draco, and Basis decoders, MikkTSpace, Potpack | available |
| `ThreeLoaders` | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs | file and format loaders | available |
| `ThreeExporters` | ThreeObjects, ThreeGeometries | exporters | available |
| `ThreeControls` | ThreeCore, ThreeObjects | orbit, transform, and related controls over platform-neutral pointer events | available |
| `ThreePostprocessing` | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler | effect composer and passes | available |
| `ThreeDSL` | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures | optional result-builder scene DSL | available |
| `ThreeSnapshotTesting` | — | in-house bitmap comparator, PNG codec, snapshot store, Metal snapshot helper | available |
| `ThreeSwift` | all stable targets | umbrella re-exports, migration typealiases, documentation landing | available |

## Current status

The package exposes the module products listed above together with the `ThreeSwift` umbrella product, which re-exports every stable module and provides the `WebGLRenderer` migration typealias. Progress against the three.js r187 documentation pages and upstream tests is tracked in the [Coverage](coverage/index.md) manifests, and the migration skill's `skills/threejs-to-three-swift/references/api-mapping.md` records the status of each translated type.

## Guides

- [Getting Started](guides/getting-started.md) — requirements, Swift Package Manager installation, a first scene, the main-actor rule, and snapshot testing.
- [Migration Guide](guides/migration-guide.md) — a step-by-step translation guide for moving three.js r187 code to ThreeSwift.
- [Architecture](guides/architecture.md) — module graph, dependency rules, concurrency model, Metal renderer, snapshot testing, and the documentation pipeline.
- [Coverage](coverage/index.md) — three.js r187 documentation page and upstream test migration coverage.
