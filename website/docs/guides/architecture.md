---
title: Architecture
sidebar_label: Architecture
description: Module graph, dependency rules, concurrency model, Metal renderer, snapshot testing, and the documentation pipeline.
sidebar_position: 3
---
ThreeSwift is a modular, dependency-free Swift package whose only renderer backend is Metal. It targets Apple platforms with iOS and macOS as first-class supported platforms, alongside declared support for tvOS and visionOS. This article describes how the targets fit together, the rules that keep the dependency graph acyclic, the concurrency and memory model, the Metal-only renderer, the in-house snapshot testing product, and the documentation pipeline.

## Module graph

Targets are ordered by dependency and can be imported individually:

| Target | Depends on | Scope |
|---|---|---|
| `ThreeMath` | — | vectors, matrices, quaternions, colors, bounds, rays, curves math, `MathUtils` |
| `ThreeMacros` / `ThreeMacrosPlugin` | swift-syntax (plugin only) | compile-time macros such as `@ThreeFlag` |
| `ThreeCore` | ThreeMath, ThreeMacros | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types |
| `ThreeTextures` | ThreeCore | `Texture` family and image sources |
| `ThreeMaterials` | ThreeCore, ThreeTextures | `Material` and built-in materials |
| `ThreeCurves` | ThreeMath | curves, paths, shapes |
| `ThreeGeometries` | ThreeCore, ThreeMath, ThreeCurves | `BufferGeometry`, built-in geometries, earcut and shape utilities |
| `ThreeObjects` | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries | meshes, lines, points, sprites, cameras, lights, scenes, helpers |
| `ThreeAnimation` | ThreeObjects | keyframe tracks, mixers, property binding |
| `ThreeAudio` | ThreeObjects | AVFoundation-backed audio |
| `ThreeRenderMetal` | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes | Metal renderer, MSL shader library, shadow maps, render targets, PMREM |
| `ThreeShaderTranspiler` | — | GLSL ES 3.00 subset to MSL translator |
| `ThreeNodes` | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries | node material graph and TSL-style authoring |
| `ThreeRenderNodeMetal` | ThreeRenderMetal, ThreeNodes | node renderer lowered to Metal |
| `ThreeCodecs` | — | pure-Swift inflate, zstd, meshopt, KTX2, Draco, and Basis decoders, MikkTSpace, Potpack |
| `ThreeLoaders` | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs | file and format loaders |
| `ThreeExporters` | ThreeObjects, ThreeGeometries | exporters |
| `ThreeControls` | ThreeCore, ThreeObjects | orbit, transform, and related controls over platform-neutral pointer events |
| `ThreePostprocessing` | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler | effect composer and passes |
| `ThreeDSL` | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures | optional result-builder scene DSL |
| `ThreeSnapshotTesting` | — | in-house bitmap comparator, PNG codec, snapshot store, Metal snapshot helper |
| `ThreeSwift` | all stable targets | umbrella re-exports, migration typealiases, documentation landing |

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

- **Pure Swift, zero runtime dependencies.** No C, C++, Objective-C, JavaScript, WASM, or Rust sources or binary targets. Products link only Apple system frameworks: Swift standard library, Foundation, simd, Metal, MetalKit, QuartzCore, CoreGraphics, ImageIO, CoreVideo, AVFoundation, Accelerate, os, Synchronization, and related system modules.
- **One build-time dependency.** `swift-syntax` is pinned to exact version `604.0.0` and is used only by the `ThreeMacrosPlugin` macro implementation target. No product links it. Any additional package dependency requires an explicit documented justification and a check-script update.
- **Acyclic, layer-ordered targets.** `ThreeDSL` and `ThreeSnapshotTesting` depend on the class API; the class API never depends on them. Renderer-only concerns stay out of scene and data modules.
- **Enforced in CI.** `Scripts/check-package.swift` checks the dependency pin, scans imports against the allowlist, rejects non-Swift source files under `Sources/`, and guards the public tree against temporary files and forbidden paths. `Scripts/check-skill-coverage.swift` verifies every public API type is listed in the migration skill's API mapping.

## Concurrency and memory model

The port keeps three.js's single-threaded scene semantics under Swift 6 strict concurrency:

- **Main-actor scene graph.** All mutable reference objects — `Object3D` and subclasses, `BufferGeometry`, `Material`, `Texture`, `MetalRenderer`, loaders, controls, and animation mixers — are `@MainActor`.
- **Sendable value types.** Pure value types such as `Vector3`, `Matrix4`, `Color`, geometry data payloads, decoded asset payloads, and `SnapshotBitmap` are `Sendable` structs. Math stores native Float32 simd values (`SIMD3<Float>`, `simd_float4x4`, `simd_quatf`) and matrices stay column-major, matching three.js `elements` order.
- **Background work with explicit handoff.** Background work runs in `nonisolated` functions or `Task.detached` over `Sendable` payloads; results are applied back on the main actor. Scene objects never leave the main actor.
- **One audited escape hatch.** Only `Sources/ThreeRenderMetal/MetalBox.swift` may use `@unchecked Sendable`, wrapping Metal objects such as `MTLDevice`, command queues, pipelines, and libraries. The package check script enforces this.
- **GPU ownership.** CPU objects hold no GPU handles. `MetalRenderer` owns caches keyed by `ObjectIdentifier` with weak-key boxes; `dispose()` invalidates entries through renderer registration, and renderer `dispose()` releases all caches. Three.js internal change callbacks on `Euler` and `Quaternion` are replaced by explicit sync methods called by `Object3D`, keeping the math value types free of closures.

## Metal-only renderer

There is one renderer target, `ThreeRenderMetal`, and one renderer backend. `MetalRenderer` replaces `WebGLRenderer`, and `NodeMetalRenderer` replaces `WebGPURenderer`; migration typealiases exist for translation convenience but there is no renderer protocol or backend abstraction.

- **Canvas abstraction.** `MetalCanvas` wraps a `CAMetalLayer` or an `MTKView`; `OffscreenMetalCanvas` handles headless rendering and snapshots.
- **Frame flow.** Matrix updates → `projectObject` (visibility, layers, frustum culling) → render list sorting with three.js `painterSortStable`/`reversePainterSortStable` keys → shadow pass → opaque, transmissive, and transparent passes → background → output.
- **Program cache.** Cache keys mirror three.js feature defines (`SHADER_NAME`, light counts, shadow flags, fog, morph, skinning, instancing, clipping, tone mapping, color space) so pipeline permutations track material features.
- **Shaders.** Built-in shaders are hand-ported to Metal Shading Language and assembled from Swift string chunks, with defines injected like three.js `WebGLProgram`. `ShaderMaterial` and `RawShaderMaterial` GLSL is translated by the pure-Swift `ThreeShaderTranspiler` for the GLSL ES 3.00 subset used by three.js; unsupported constructs fail with a diagnostic that includes source location and a caret snippet. `MetalShaderMaterial` is the native MSL escape hatch. Shaders compile at runtime through `MTLDevice.makeLibrary(source:)`.
- **State and uploads.** `MetalRenderState` is a value type covering depth, stencil, blend, cull and side, viewport and scissor, clear color, and tone mapping. Vertex and index data upload into `MTLBuffer` backed by three.js-like typed arrays, textures use `MTLTexture` with sampler state derived from `Texture` properties, and uniform blocks use explicit layouts with `MemoryLayout` packing assertions.
- **Animation loop.** `renderer.setAnimationLoop` uses a `CADisplayLink`-backed loop with an injectable scheduler for tests.
- **Documented platform differences.** `Line` and `LineSegments` primitives are 1 pixel wide (use `Line2`), maximum point size is device-dependent, `powerPreference` is ignored, and `forceContextLoss()` is a no-op.

## Testing and snapshots

- **Swift Testing** is the test framework. three.js test cases are ported first, preserving test names, then extended with Swift-specific coverage. XCTest is used only where macro expansion testing needs `SwiftSyntaxMacrosTestSupport`.
- **`ThreeSnapshotTesting`** is an in-house product with no external dependencies:
  - `SnapshotBitmap` — RGBA8 premultiplied sRGB pixel buffer with value semantics.
  - `SnapshotTolerance` — `maxChannelDelta`, `maxMismatchedPixelFraction`, and `maxMeanAbsoluteError`.
  - `SnapshotComparator` — pixel comparison, mean absolute error, mismatched pixel count, and a difference image.
  - `SnapshotPNG` — PNG encoding and decoding through ImageIO and CoreGraphics.
  - `SnapshotStore` — goldens at `Tests/__Snapshots__/<TestModule>/<TestFileStem>/<name>.png`, record mode via `THREE_SWIFT_SNAPSHOT_RECORD=1`, filtering via `THREE_SWIFT_SNAPSHOT_FILTER`, a CI guard that throws `SnapshotError.recordingOnCI` when `CI` is set, and failure artifacts under `.build/snapshot-diffs/<module>/<fileStem>/`.
- **Metal snapshots.** The `MetalSnapshot.render(scene:camera:...)` helper drives `OffscreenMetalCanvas`, `MetalRenderer`, and readback into `SnapshotBitmap`. Goldens are committed and reviewed by maintainers, CI never records, and `THREE_SWIFT_REQUIRE_METAL=1` turns a missing Metal device into a failure.

## Documentation pipeline

- **Docusaurus site.** `website/` contains a statically generated Docusaurus site built to `website/build/` and deployed to GitHub Pages at [https://xquezme.github.io/three-swift-metal/](https://xquezme.github.io/three-swift-metal/). No hosted search service or external API is used.
- **Content.** The landing page, guides, and module overviews live under `website/docs/`. API reference pages under `website/docs/api/<Module>/<Type>.md` are generated from public Swift declarations and their documentation comments by `website/scripts/generate-api-docs.mjs`; run `npm --prefix website run docs:api` after changing public API and commit the regenerated pages. Never edit generated API pages by hand.
- **Versioned docs.** Released documentation snapshots live under `website/versioned_docs/<version>/` with matching sidebars in `website/versioned_sidebars/` and the published list in `website/versions.json`. `docs.lastVersion` serves the newest release at `/docs/`; the current docs are published as Next at `/docs/next/`. Create a snapshot with `npm --prefix website run docs:version <version>` and never edit a past snapshot by hand.
- **Paired examples.** Every documentation code example is a pair of adjacent fenced blocks: `js` first, `swift` second. A progressive-enhancement script presents each pair as a Three.js / Three.swift language switch, while the static HTML keeps both blocks for indexing. Non-example fences such as `bash` and `text` are not paired, and generated declaration blocks use a titled fence. `Scripts/check-docs.swift` scans Swift documentation comments and the Markdown under `website/docs/` and `website/versioned_docs/` and fails when a `js` fence is not immediately followed by a `swift` fence or a `swift` fence is not preceded by a `js` fence.
- **Static outputs for indexing.** `npm --prefix website run build` produces the site, a sitemap, JSON-LD metadata, `llms.txt`, `llms-full.txt`, and Markdown mirrors for each documentation page next to its HTML route.
- **Publishing.** The GitHub Actions `docs.yml` workflow installs Node, checks that generated API pages are current, builds `website/`, and deploys `website/build` to GitHub Pages.
- **Tooling boundary.** Node and Docusaurus are development-only tools under `website/`; no docs dependency enters the Swift package products. Package checks still require pure-Swift, zero-runtime-dependency products.
