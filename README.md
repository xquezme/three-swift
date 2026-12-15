<div align="center">
  <img src="assets/hero.png" alt="ThreeSwift render: teal torus knot, coral sphere, gold icosahedron, and pearl on a pedestal" width="100%">
</div>

<h1 align="center">ThreeSwift</h1>

<p align="center"><strong>A Swift port of <a href="https://threejs.org">Three.js</a> for Apple platforms. It uses Metal as the only renderer.</strong></p>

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

ThreeSwift provides the [Three.js](https://threejs.org) scene graph and class API in Swift. It has no browser layer and no WebGL layer. Mutable scene objects stay on the main actor. Math uses simd value types. Rendering uses Metal only. The package has small SwiftPM modules and no runtime dependencies.

- [🎨 **Class-for-class API**](https://xquezme.github.io/three-swift-metal/docs/guides/migration-guide): `Scene`, `Mesh`, `PerspectiveCamera`, `BufferGeometry`, materials, loaders, and exporters keep Three.js names, defaults, mutability, and behavior.
- [⚡ **Metal renderer**](https://xquezme.github.io/three-swift-metal/docs/modules/ThreeRenderMetal): lighting, PBR materials, shadows, postprocessing, render targets, instancing, MSAA, tone mapping, and readback use one Metal backend.
- [🧵 **Swift concurrency**](https://xquezme.github.io/three-swift-metal/docs/modules): `@MainActor` scene objects, renderer, views, and lifecycle monitors; actors for background state; `Sendable` value types; structured `Task` and `AsyncStream` events.
- [📱 **Apple platforms**](https://xquezme.github.io/three-swift-metal/docs/modules/ThreeRenderMetal): iOS 18+ and macOS 15+ are supported targets. tvOS 18+ and visionOS 2+ also build. The renderer handles lifecycle changes, memory warnings, pointer, key, scroll, and gesture input, Retina scale, Reduce Motion, ProMotion pacing, and display changes.
- [🔭 **Metal features**](https://xquezme.github.io/three-swift-metal/docs/modules/ThreeRenderMetal): device capabilities, GPU capture, frame metrics, async readback, and ray tracing with acceleration structures.
- [🧩 **Objective-C support**](Examples/ObjectiveC): the `ThreeObjC` product provides scenes, geometry, materials, lights, a Metal host, and an offscreen PNG renderer. It includes a macOS example.
- [🧩 **Modules**](https://xquezme.github.io/three-swift-metal/docs/modules): math, core, textures, materials, nodes/TSL, curves, geometries, objects, renderer, animation, audio, controls, loaders, exporters, postprocessing, and the optional `ThreeDSL` builder.
- [📚 **Paired docs**](https://xquezme.github.io/three-swift-metal/): each example shows Three.js, optional TypeScript, and Three.swift tabs. The API reference comes from source comments. [`skills/threejs-to-three-swift`](skills/threejs-to-three-swift/SKILL.md) provides the migration workflow.

## Get started

Read the [documentation](https://xquezme.github.io/three-swift-metal/docs/guides/getting-started) to install ThreeSwift and render a scene. The [migration guide](https://xquezme.github.io/three-swift-metal/docs/guides/migration-guide) covers types, parameter structs, math, renderers, loaders, shaders, and concurrency. Run the [Showcase example](Examples/Showcase) for a full scene.

## Requirements

- iOS 18+ and macOS 15+ as supported targets; tvOS 18+ and visionOS 2+ declared
- Swift 6.2+ and Xcode 26+

## Installation

SwiftPM only:

```swift
dependencies: [
    .package(url: "https://github.com/xquezme/three-swift-metal.git", from: "0.1.0")
]
```

`0.1.0` has no tag yet. Use a branch or local path until the first release.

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

```typescript
import * as THREE from 'three';

const scene: THREE.Scene = new THREE.Scene();
const camera: THREE.PerspectiveCamera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry: THREE.BoxGeometry = new THREE.BoxGeometry(1, 1, 1);
const material: THREE.MeshStandardMaterial = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh: THREE.Mesh = new THREE.Mesh(geometry, material);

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

[`Examples/Showcase`](Examples/Showcase) is a macOS SwiftPM app. It renders a physical-material scene with clearcoat, iridescence, soft shadows, colored lights, and 4× MSAA. It also renders [`assets/hero.png`](assets/hero.png) offscreen at 1600×1000.

[`Examples/ObjectiveC`](Examples/ObjectiveC) is a macOS Objective-C app that uses the `ThreeObjC` product. It supports an interactive window and `--render <output.png>`.

```bash
make example-run          # interactive Metal window
make example-render       # regenerate assets/hero.png through ThreeSwift
make example-objc-run     # interactive Objective-C window
make example-objc-render  # offscreen Objective-C PNG render
```

## Platform support

iOS 18+ and macOS 15+ are supported targets. Both platforms use the same Swift sources, Metal renderer, loaders, audio, and controls APIs. Platform differences use `#if os(iOS)` or `#if os(macOS)` in the files that need them. For example, `AudioContext.start()` activates the shared `AVAudioSession` for playback on iOS. macOS uses the default output device. `CAMetalLayerCanvas` works with a `CAMetalLayer` on both platforms. `OffscreenMetalCanvas` needs no view.

Build and test both platforms:

```bash
make build
make test
make apple-platforms
make ios-test IOS_SIM_TEST_DESTINATION='platform=iOS Simulator,name=iPhone 17'
make check
```

Run `make help` to list all targets. Targets are grouped under `Makefile.d/*.mk`. CI runs the macOS build and tests, the iOS device build, and the iOS Simulator build.

## Documentation

Docs use Docusaurus and publish at <https://xquezme.github.io/three-swift-metal/>. The site has guides, module overviews, generated API reference, and versioned docs. Build locally with `make docs-build` or `Scripts/build-docs.sh`. See [docs/README.md](docs/README.md) for the docs workflow and release versioning.

## Project organization

| Path | Description |
| --- | --- |
| [`Sources/`](Sources) | SwiftPM library targets: math, core, textures, materials, renderer, loaders, nodes/TSL, exporters, and postprocessing. |
| [`Tests/`](Tests) | Swift Testing test suites. |
| [`Examples/Showcase/`](Examples/Showcase) | macOS SwiftPM example app and offscreen renderer for the README image. |
| [`Examples/ObjectiveC/`](Examples/ObjectiveC) | macOS Objective-C example for the `ThreeObjC` product. |
| [`assets/`](assets) | README artwork rendered with ThreeSwift. |
| [`docs/`](docs) | Docusaurus source, theme, and build scripts. |
| [`skills/threejs-to-three-swift/`](skills/threejs-to-three-swift) | Migration skill for Three.js to ThreeSwift translation. |
| [`Scripts/`](Scripts) | Validation and docs generation scripts. |
| [`Makefile.d/`](Makefile.d) | Build, test, quality, platform, docs, release, and example tasks. |

## Contributing

Send ported classes, Swift extensions, renderer changes, documentation, and bug fixes. Read [CONTRIBUTING.md](CONTRIBUTING.md) first. Follow the [Code of Conduct](CODE_OF_CONDUCT.md). Use the issue forms for bugs and feature requests. See [SUPPORT.md](SUPPORT.md) and [SECURITY.md](SECURITY.md) for help and security reports.

Use Conventional Commits. Include tests, docs, and snapshot coverage in each port change.

## License

MIT. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
