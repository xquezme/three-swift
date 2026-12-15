---
title: Architecture
sidebar_label: Architecture
description: Module graph, dependency rules, concurrency, Metal renderer, and documentation.
sidebar_position: 3
---
ThreeSwift is a modular Swift package with no runtime dependencies. Metal is the only renderer. iOS and macOS are supported targets. tvOS and visionOS also build. This page describes the module graph, dependency rules, concurrency model, Metal renderer, and documentation pipeline.

## Module graph

Targets follow the dependency order below. You can import each target separately.

| Target | Depends on | Scope |
|---|---|---|
| `ThreeMath` | — | Vectors, matrices, quaternions, colors, bounds, rays, curve math, `MathUtils` |
| `ThreeMacros` / `ThreeMacrosPlugin` | swift-syntax (plugin only) | Compile-time macros such as `@ThreeFlag` |
| `ThreeCore` | ThreeMath, ThreeMacros | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types |
| `ThreeTextures` | ThreeCore | `Texture` types and image sources |
| `ThreeMaterials` | ThreeCore, ThreeTextures | `Material` and built-in materials |
| `ThreeCurves` | ThreeMath | Curves, paths, shapes |
| `ThreeGeometries` | ThreeCore, ThreeMath, ThreeCurves | `BufferGeometry`, built-in geometries, earcut, shape utilities |
| `ThreeObjects` | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries | Meshes, lines, points, sprites, cameras, lights, scenes, helpers |
| `ThreeAnimation` | ThreeObjects | Keyframe tracks, mixers, property binding |
| `ThreeAudio` | ThreeObjects | AVFoundation audio |
| `ThreeRenderMetal` | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes | Metal renderer, MSL shader library, shadow maps, render targets, PMREM |
| `ThreeShaderTranspiler` | — | GLSL ES 3.00 subset to MSL translator |
| `ThreeNodes` | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries | Node material graph and TSL-style authoring |
| `ThreeRenderNodeMetal` | ThreeRenderMetal, ThreeNodes | Node renderer lowered to Metal |
| `ThreeCodecs` | — | Inflate, zstd, Meshopt, KTX2, Draco, Basis decoders, MikkTSpace, Potpack |
| `ThreeLoaders` | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs | File and format loaders |
| `ThreeExporters` | ThreeObjects, ThreeGeometries | Exporters |
| `ThreeControls` | ThreeCore, ThreeObjects | Orbit, transform, and other controls over pointer events |
| `ThreePostprocessing` | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler | Effect composer and passes |
| `ThreeDSL` | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures | Optional result-builder scene builder |
| `ThreeSnapshotTesting` | — | Bitmap comparator, PNG codec, snapshot store, Metal snapshot helper |
| `ThreeSwift` | All stable targets | Umbrella re-exports and migration typealiases |

```text
ThreeMath ── ThreeCore ── ThreeTextures ── ThreeMaterials
   │            │              │
   │            ├── ThreeCurves ── ThreeGeometries
   │            │                    │
   │            └── ThreeObjects ────┴── ThreeAnimation ── ThreeRenderMetal
   │                   │                    │                  │
   │                   ├── ThreeAudio       │                  ├── ThreePostprocessing
   │                   └── ThreeDSL         │                  └── ThreeRenderNodeMetal
   │
   ├── ThreeCurves
   ├── ThreeShaderTranspiler
   └── ThreeSnapshotTesting

ThreeLoaders ── ThreeCore, ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs
ThreeExporters ── ThreeObjects, ThreeGeometries
ThreeNodes ── ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries
```

## Dependency rules

- **Swift products, no runtime dependencies.** Products link Apple system frameworks only. Examples: Swift standard library, Foundation, simd, Metal, MetalKit, QuartzCore, CoreGraphics, ImageIO, CoreVideo, AVFoundation, Accelerate, os, and Synchronization. Do not add C, C++, Objective-C, JavaScript, WASM, or Rust sources or binary targets. `Examples/ObjectiveC` is the only Objective-C source tree.
- **One build-time dependency.** `swift-syntax` is pinned to `604.0.0`. Only `ThreeMacrosPlugin` uses it. No product links it. Each new package dependency needs a documented reason and a check-script update.
- **Acyclic targets.** `ThreeDSL` and `ThreeSnapshotTesting` depend on the class API. The class API does not depend on them. Renderer code stays in renderer modules.
- **CI checks.** CI runs package policy, platform builds, tests, and docs checks.

## Concurrency and memory

ThreeSwift keeps single-threaded Three.js scene semantics with Swift 6 strict concurrency.

- **Main-actor scene graph.** `Object3D` and subclasses, `BufferGeometry`, `Material`, `Texture`, `MetalRenderer`, loaders, controls, and animation mixers are `@MainActor`.
- **Sendable value types.** `Vector3`, `Matrix4`, `Color`, geometry payloads, decoded asset payloads, and `SnapshotBitmap` are `Sendable` structs. Math uses Float32 simd values: `SIMD3<Float>`, `simd_float4x4`, and `simd_quatf`. Matrices use column-major order and match Three.js `elements` order.
- **Background work.** Run background work in `nonisolated` functions or `Task.detached` with `Sendable` payloads. Apply results on the main actor. Keep scene objects on the main actor.
- **One escape hatch.** Only `Sources/ThreeRenderMetal/MetalBox.swift` may use `@unchecked Sendable`. It wraps Metal objects such as `MTLDevice`, command queues, pipelines, and libraries. The package check script enforces this rule.
- **GPU ownership.** CPU objects hold no GPU handles. `MetalRenderer` owns caches keyed by `ObjectIdentifier` with weak-key boxes. `dispose()` invalidates entries through renderer registration. Renderer `dispose()` releases all caches. `Object3D` calls explicit sync methods on `Euler` and `Quaternion`. Math value types have no closures.

## Metal renderer

`ThreeRenderMetal` has one renderer backend. `MetalRenderer` replaces `WebGLRenderer`. `NodeMetalRenderer` replaces `WebGPURenderer`. Migration typealiases exist for translation. There is no renderer protocol or backend abstraction.

- **Canvas.** `MetalCanvas` wraps a `CAMetalLayer` or an `MTKView`. `OffscreenMetalCanvas` handles headless rendering and snapshots.
- **Frame flow.** Update matrices. Run `projectObject` for visibility, layers, and frustum culling. Sort the render list with Three.js `painterSortStable` and `reversePainterSortStable` keys. Run shadow, opaque, transmissive, and transparent passes. Draw the background. Write the output.
- **Program cache.** Cache keys match Three.js feature defines: `SHADER_NAME`, light counts, shadow flags, fog, morph, skinning, instancing, clipping, tone mapping, and color space.
- **Shaders.** Built-in shaders use Metal Shading Language and Swift string chunks. Defines are injected like Three.js `WebGLProgram`. `ShaderMaterial` and `RawShaderMaterial` GLSL goes through `ThreeShaderTranspiler` for the GLSL ES 3.00 subset used by Three.js. Unsupported constructs fail with source location and a caret snippet. `MetalShaderMaterial` accepts native MSL. Shaders compile at runtime with `MTLDevice.makeLibrary(source:)`.
- **State and uploads.** `MetalRenderState` is a value type for depth, stencil, blend, cull and side, viewport and scissor, clear color, and tone mapping. Vertex and index data use `MTLBuffer` and Three.js-like typed arrays. Textures use `MTLTexture` and sampler state from `Texture` properties. Uniform blocks use explicit layouts and `MemoryLayout` packing checks.
- **Animation loop.** `renderer.setAnimationLoop` uses a `CADisplayLink` loop with an injectable scheduler for tests.
- **Platform differences.** `Line` and `LineSegments` draw at 1 pixel. Use `Line2` for wider lines. Maximum point size is device-dependent. `powerPreference` is ignored. `forceContextLoss()` does nothing.


## Documentation

- **Site.** Docusaurus builds `docs/` to `docs/build/`. GitHub Pages serves it at [https://xquezme.github.io/three-swift-metal/](https://xquezme.github.io/three-swift-metal/). There is no hosted search service and no external API at runtime.
- **Content.** The landing page, guides, and module pages live under `docs/docs/`. `docs/scripts/generate-api-docs.mjs` generates `docs/docs/api/<Module>/<Type>.md` from public Swift declarations and doc comments. Run `npm --prefix docs run docs:api` after public API changes. Do not edit generated API pages by hand.
- **Versioned docs.** Released snapshots live under `docs/versioned_docs/<version>/` with sidebars in `docs/versioned_sidebars/` and a list in `docs/versions.json`. `docs.lastVersion` serves the newest release at `/docs/`. Current docs use Next at `/docs/next/`. Create a snapshot with `npm --prefix docs run docs:version <version>`. Do not edit a past snapshot by hand.
- **Paired examples.** Each example is a `js` fence followed by a `swift` fence. You may put a `typescript` fence between them. A script shows one Three.js, TypeScript, or Three.swift switch for each group. Static HTML keeps all blocks for indexing. Do not pair `bash` or `text` fences.
- **Static outputs.** `npm --prefix docs run build` writes the site, sitemap, JSON-LD metadata, `llms.txt`, `llms-full.txt`, and Markdown mirrors for each docs page.
- **Publishing.** `.github/workflows/docs.yml` installs Node, checks generated API pages, builds `docs/`, and deploys `docs/build` to GitHub Pages.
- **Tooling.** Node and Docusaurus are development tools under `docs/`. No docs dependency enters Swift products.
