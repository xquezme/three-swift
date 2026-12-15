---
title: Architecture
sidebar_label: Architecture
description: Module graph, concurrency, Metal renderer, and platform rules for ThreeSwift.
sidebar_position: 3
---

ThreeSwift is a modular Swift package. It has no runtime dependencies. Metal is the only renderer. iOS and macOS are supported targets. tvOS and visionOS also build. This page describes the module graph, concurrency model, Metal renderer, and platform rules.

## Module graph

Targets follow the dependency order below. They are grouped into local sub-packages: `ThreeFoundation` holds `ThreeMacros`, `ThreeMath`, `ThreeCodecs`, `ThreeShaderTranspiler`, and `ThreeCore`; `ThreeRendering` holds `ThreeTextures`, `ThreeMaterials`, `ThreeCurves`, `ThreeGeometries`, `ThreeObjects`, and `ThreeNodes`; `ThreeMetal` holds `ThreeRenderMetal`; and `ThreeAuthoring` holds the remaining authoring targets. Import each target separately or import `ThreeSwift`. Enable the `ObjC` package trait to compile the built-in Objective-C facades into `ThreeSwift`. Each facade source file sits in an `ObjC` folder beside its Swift target.

| Target | Depends on | Scope |
|---|---|---|
| `ThreeMath` | — | Vectors, matrices, quaternions, colors, bounds, rays, curve math, `MathUtils` |
| `ThreeCore` | ThreeMath | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types |
| `ThreeTextures` | ThreeCore | `Texture` types and image sources |
| `ThreeMaterials` | ThreeCore, ThreeTextures | `Material` and built-in materials |
| `ThreeCurves` | ThreeMath | Curves, paths, shapes |
| `ThreeGeometries` | ThreeCore, ThreeMath, ThreeCurves | `BufferGeometry`, built-in geometries, earcut, shape utilities |
| `ThreeObjects` | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries | Meshes, lines, points, sprites, cameras, lights, scenes, helpers |
| `ThreeAnimation` | ThreeObjects | Keyframe tracks, mixers, property binding |
| `ThreeAudio` | ThreeObjects | AVFoundation audio |
| `ThreeHelpers` | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeTextures | Axes, grids, bounds, light, camera, and skeleton helpers |
| `ThreeControls` | ThreeCore, ThreeObjects | Orbit, transform, arcball, drag, and pointer lock controls |
| `ThreeRenderMetal` | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes | Metal renderer, MSL shader library, shadow maps, render targets, PMREM, SwiftUI host |
| `ThreeShaderTranspiler` | — | GLSL ES 3.00 vertex, fragment, and compute to MSL translator |
| `ThreeNodes` | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries, ThreeObjects | Node material graph and TSL authoring |
| `ThreeCodecs` | — | Inflate, Zstd, KTX2, Potpack, ZIP codecs |
| `ThreeLoaders` | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs | File and format loaders |
| `ThreeExporters` | ThreeObjects, ThreeGeometries | Exporters |
| `ThreePostprocessing` | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler | Effect composer and passes |
| `ThreeDSL` | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures, ThreeHelpers | Optional result-builder scene builder |


## Dependency rules

- **Pure Swift products.** Products link Apple system frameworks only. Examples: Swift standard library, Foundation, simd, Metal, MetalKit, QuartzCore, CoreGraphics, ImageIO, CoreVideo, AVFoundation, Accelerate, os, and Synchronization. `Examples/ObjectiveC` is the only Objective-C source tree.
- **Acyclic targets.** `ThreeDSL` depends on the class API. The class API does not depend on `ThreeDSL`. Renderer code stays in renderer modules.
- **One renderer.** `MetalRenderer` is the only renderer. There are no WebGL, WebGPU, CSS, or SVG renderer types and no migration typealiases. There is no renderer backend abstraction.

## Concurrency and memory

ThreeSwift keeps single-threaded Three.js scene semantics with Swift 6 strict concurrency.

- **Single-owner scene graph.** `Object3D` and subclasses, `BufferGeometry`, `Material`, `Texture`, `MetalRenderer`, loaders, controls, and animation mixers are nonisolated mutable reference types. Mutate each object from one owner task.
- **Sendable value types.** `Vector3`, `Matrix4`, `Color`, geometry payloads, decoded asset payloads, and snapshot types are `Sendable` structs. Use snapshots to pass scene state between tasks. Math uses Float32 simd values: `SIMD3<Float>`, `simd_float4x4`, and `simd_quatf`. Matrices use column-major order and match Three.js `elements` order.
- **Background work and shared state.** Run background work in `nonisolated` functions marked `@concurrent` or in structured task groups with `Sendable` payloads. Use `Mutex` for short-lived shared state and actors for asynchronous coordinators. Apply scene changes on the owner task. Platform views, SwiftUI hosting views, lifecycle monitors, and UI-bound Objective-C facades use `@MainActor`; `MTKViewCanvas` bridges synchronous canvas access to the main thread.
- **GPU ownership.** CPU objects hold no GPU handles. `MetalRenderer` owns caches keyed by `ObjectIdentifier` with weak-key boxes. `dispose()` invalidates entries through renderer registration. Renderer `dispose()` releases all caches. `Object3D` calls explicit sync methods on `Euler` and `Quaternion`. Math value types have no closures.

## Metal renderer

`ThreeRenderMetal` has one renderer backend: `MetalRenderer`.

- **Canvas.** `MetalCanvas` wraps a `CAMetalLayer` or an `MTKView`. `OffscreenMetalCanvas` handles headless rendering and snapshots.
- **Frame flow.** Update matrices. Run `projectObject` for visibility, layers, and frustum culling. Sort the render list with Three.js `painterSortStable` and `reversePainterSortStable` keys. Run shadow, opaque, transmissive, and transparent passes. Draw the background. Write the output.
- **Program cache.** Cache keys match Three.js feature defines: `SHADER_NAME`, light counts, shadow flags, fog, morph, skinning, instancing, clipping, tone mapping, and color space.
- **Shaders.** Built-in shaders use Metal Shading Language and Swift string chunks. The renderer injects defines per shader permutation. `ShaderMaterial` and `RawShaderMaterial` GLSL goes through `ThreeShaderTranspiler` for the GLSL ES 3.00 subset used by Three.js. Unsupported constructs fail with source location and a caret snippet. `MetalShaderMaterial` accepts native MSL. Shaders compile at runtime with `MTLDevice.makeLibrary(source:)`.
- **State and uploads.** `MetalRenderState` is a value type for depth, stencil, blend, cull and side, viewport and scissor, clear color, and tone mapping. Vertex and index data use `MTLBuffer` and Three.js-like typed arrays. Textures use `MTLTexture` and sampler state from `Texture` properties. Uniform blocks use explicit layouts and `MemoryLayout` packing checks.
- **Animation loop.** `renderer.setAnimationLoop` uses a `CADisplayLink` loop.
- **Platform differences.** `Line` and `LineSegments` draw at 1 pixel. Use `Line2` for wider lines. Maximum point size is device-dependent. `powerPreference` is ignored. `forceContextLoss()` does nothing.
