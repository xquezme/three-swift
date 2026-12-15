<div align="center">
  <img src="assets/hero.png" alt="ThreeSwift showcase rendered with Metal: an iridescent teal torus knot, coral sphere, gold icosahedron, and pearl on a pedestal" width="100%">
</div>

<h1 align="center">ThreeSwift</h1>

<p align="center"><strong>A pure-Swift, Metal-only port of three.js r187 for Apple platforms.</strong></p>

<p align="center">
  <a href="https://github.com/xquezme/three-swift-metal/actions/workflows/ci.yml"><img src="https://github.com/xquezme/three-swift-metal/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://xquezme.github.io/three-swift-metal/"><img src="https://img.shields.io/badge/docs-GitHub%20Pages-4B32C3?style=flat-square" alt="Documentation"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-yellow?style=flat-square" alt="MIT License"></a>
  <a href="Package.swift"><img src="https://img.shields.io/badge/SwiftPM-compatible-brightgreen?style=flat-square" alt="Swift Package Manager"></a>
  <a href="Package.swift"><img src="https://img.shields.io/badge/Swift-6.2%2B-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.2+"></a>
  <a href="Package.swift"><img src="https://img.shields.io/badge/platforms-iOS%2018%2B%20%7C%20macOS%2015%2B%20%7C%20tvOS%2018%2B%20%7C%20visionOS%202%2B-blue?style=flat-square" alt="Platforms"></a>
  <a href="https://developer.apple.com/metal/"><img src="https://img.shields.io/badge/renderer-Metal-5B6EE1?style=flat-square&logo=apple&logoColor=white" alt="Metal renderer"></a>
  <a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square" alt="PRs welcome"></a>
</p>

<p align="center"><sub>Rendered with ThreeSwift and Metal by <a href="Examples/Showcase">Examples/Showcase</a>.</sub></p>

ThreeSwift brings the three.js r187 scene graph and class API to Swift and Apple platforms without a browser or WebGL layer. Mutable scene objects stay on the main actor, math uses native simd value types, rendering runs only on Metal, and the package is split into small SwiftPM modules with zero runtime dependencies.

- [🎨 **Class-for-class API**](https://xquezme.github.io/three-swift-metal/docs/guides/migration-guide): `Scene`, `Mesh`, `PerspectiveCamera`, `BufferGeometry`, materials, loaders, and exporters keep three.js r187 names, defaults, mutability, and behavior so existing code translates line by line.
- [⚡ **Metal-only renderer**](https://xquezme.github.io/three-swift-metal/docs/modules/ThreeRenderMetal): lighting, PBR materials, shadows, postprocessing, render targets, instancing, MSAA, tone mapping, and snapshot readback run through a single Metal backend.
- [🧵 **Swift concurrency**](https://xquezme.github.io/three-swift-metal/docs/modules): `@MainActor` for scene objects, renderer, views, and lifecycle monitors; actors for isolated background state; `Sendable` value types; structured `Task` and `AsyncStream` event delivery.
- [📱 **Full platform integration**](https://xquezme.github.io/three-swift-metal/docs/modules/ThreeRenderMetal): iOS 18+ and macOS 15+ are first-class, with tvOS 18+ and visionOS 2+ declared; lifecycle transitions, memory warnings, pointer/key/scroll/gesture input, Retina scaling, Reduce Motion, ProMotion pacing, and display configuration are part of the renderer surface.
- [🔭 **Metal capabilities exposed to Swift**](https://xquezme.github.io/three-swift-metal/docs/modules/ThreeRenderMetal): device capability introspection, GPU frame capture, frame metrics, asynchronous readback, and ray tracing with acceleration structures.
- [🧩 **Modular SwiftPM package**](https://xquezme.github.io/three-swift-metal/docs/modules): small library products covering math, core, textures, materials, nodes/TSL, curves, geometries, objects, renderer, animation, audio, controls, loaders, exporters, postprocessing, snapshot testing, and the optional `ThreeDSL` result-builder layer.
- [🖼️ **Snapshot-verified rendering**](Docs/coverage/README.md): an in-house `ThreeSnapshotTesting` product verifies 1024×1024 MSAA goldens with pixel tolerances, and every changed image is inspected before commit.
- [📚 **Paired docs and migration skill**](https://xquezme.github.io/three-swift-metal/): every documentation example pairs Three.js and Three.swift in adjacent tabs, the API reference is generated from source comments, and [`skills/threejs-to-three-swift`](skills/threejs-to-three-swift/SKILL.md) packages the translation workflow as an installable skill.

> **Status:** pre-alpha. The public API is under active porting; [coverage manifests](Docs/coverage/README.md) track every upstream documentation page and test file.

## Get started

Read the [documentation](https://xquezme.github.io/three-swift-metal/docs/guides/getting-started) to install ThreeSwift and render a first scene. If you are bringing existing code across, the [migration guide](https://xquezme.github.io/three-swift-metal/docs/guides/migration-guide) walks through types, parameter structs, math, renderers, loaders, shaders, and concurrency. For a complete scene, run the [Showcase example](Examples/Showcase).

## Requirements

- iOS 18+ and macOS 15+ as first-class supported platforms, with tvOS 18+ and visionOS 2+ also declared
- Swift 6.2+ / Xcode 26+ (developed with Swift 6.4, Xcode 27.1)
- A Metal-capable Mac for snapshot tests

## Installation

SwiftPM only:

```swift
dependencies: [
    .package(url: "https://github.com/xquezme/three-swift-metal.git", from: "0.1.0")
]
```

`0.1.0` has not been tagged yet; add the package from a branch or local path until the first release.

## Quick start

```js
import * as THREE from 'three';

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry = new THREE.BoxGeometry(1, 1, 1);
const material = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;
```

```swift
import ThreeSwift

@MainActor
func quickStart(canvas: MetalCanvas) throws {
    let scene = Scene()
    let camera = PerspectiveCamera(75, 16.0 / 9.0, 0.1, 1000)
    let geometry = BoxGeometry(1, 1, 1)
    let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00))
    let mesh = Mesh(geometry: geometry, material: material)

    scene.add(mesh)
    camera.position.z = 5
    let renderer = MetalRenderer(canvas: canvas)
    renderer.render(scene, camera)
}
```

## Examples

[`Examples/Showcase`](Examples/Showcase) is a runnable macOS SwiftPM app that builds a physical-material scene with clearcoat, iridescence, soft shadows, colored lights, and 4× MSAA. It also renders [`assets/hero.png`](assets/hero.png) offscreen at 1600×1000.

```bash
make example-run       # interactive Metal window
make example-render    # regenerate assets/hero.png through ThreeSwift
```

## Platform support

iOS 18+ and macOS 15+ are first-class targets: the same Swift sources, Metal renderer, loaders, audio, and controls APIs are available on both. Platform differences sit behind `#if os(iOS)` or `#if os(macOS)` in the files that need them; for example, `AudioContext.start()` activates the shared `AVAudioSession` for playback on iOS, while macOS uses the default output device. `CAMetalLayerCanvas` works with a `CAMetalLayer` on either platform, and `OffscreenMetalCanvas` needs no view.

Build checks for both platforms:

```bash
make build
make test
make apple-platforms
make ios-test IOS_SIM_TEST_DESTINATION='platform=iOS Simulator,name=iPhone 17'
make check
```

`make help` lists all modular targets, including `make build-release`, `make lint`, `make test-filter FILTER=<pattern>`, `make snapshot-verify`, `make snapshot-record FILTER=<pattern>`, `make docs-install`, `make docs-build`, and `make docs-version VERSION=X.Y.Z`. Targets are grouped under `Makefile.d/*.mk`.

CI runs the macOS build and tests alongside the iOS device and Simulator builds.

## Documentation

Docs are built with Docusaurus as a static site and published at <https://xquezme.github.io/three-swift-metal/>. The site includes guides, module overviews, generated API reference, and versioned docs (`0.1.0` at `/docs/`, current docs as Next at `/docs/next/`). Build them locally with `make docs-build` or `Scripts/build-docs.sh`. See [website/README.md](website/README.md) for the documentation workflow and release versioning steps.

## Project organization

| Path | Description |
| --- | --- |
| [`Sources/`](Sources) | Modular SwiftPM library targets from math and core through renderer, loaders, nodes/TSL, exporters, and postprocessing. |
| [`Tests/`](Tests) | Swift Testing unit, integration, and snapshot suites with golden images under `Tests/__Snapshots__/`. |
| [`Examples/Showcase/`](Examples/Showcase) | Runnable macOS SwiftPM example app and offscreen renderer for the README hero image. |
| [`assets/`](assets) | README artwork rendered through ThreeSwift. |
| [`website/`](website) | Docusaurus documentation source, theme, and build scripts. |
| [`Docs/coverage/`](Docs/coverage) | Upstream documentation page and test migration manifests. |
| [`skills/threejs-to-three-swift/`](skills/threejs-to-three-swift) | Installable migration skill for translating Three.js projects to ThreeSwift. |
| [`Scripts/`](Scripts) | Validation, coverage, and documentation generation scripts. |
| [`Makefile.d/`](Makefile.d) | Modular build, test, quality, platform, docs, release, and example tasks. |

## Coverage

- [Docs page coverage](Docs/coverage/docs-pages.md) maps all 836 three.js r187 documentation pages to ThreeSwift modules, types, or status.
- [Upstream test migration](Docs/coverage/upstream-tests.md) tracks all 269 upstream test files against Swift Testing suites.
- [Coverage methodology](Docs/coverage/README.md) explains statuses, snapshot counts, and regeneration.

## Contributing

Contributions are welcome, whether it is a ported class, an idiomatic Swift extension, a renderer improvement, documentation, or a bug fix. Start with [CONTRIBUTING.md](CONTRIBUTING.md), follow the [Code of Conduct](CODE_OF_CONDUCT.md), and use the issue forms for bugs and feature requests. For help and security reporting, see [SUPPORT.md](SUPPORT.md) and [SECURITY.md](SECURITY.md).

Commit with Conventional Commits; every port PR includes corresponding tests, docs, and snapshot coverage where rendering changes.

## License

MIT. Three.js is MIT, copyright © 2010-2026 three.js authors. See [LICENSE](LICENSE), [LICENSE-THREE.JS](LICENSE-THREE.JS), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
