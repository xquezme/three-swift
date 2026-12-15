---
title: Getting Started
sidebar_label: Getting Started
description: Requirements, installation, a first scene, and the main-actor rule for ThreeSwift.
sidebar_position: 1
---
ThreeSwift is a Swift port of Three.js for Apple platforms. It uses Metal as the only renderer. It keeps the Three.js class API, including `Scene`, `Mesh`, `PerspectiveCamera`, and mutable properties. It adds Swift value-type math and an optional result-builder layer. This guide covers requirements, installation, a first scene, and the main-actor rule.

## Requirements

- iOS 18+ and macOS 15+ are supported targets. tvOS 18+ and visionOS 2+ also build by default.
- Swift 6.2+ and Xcode 26+
- A Metal-capable device for rendering

## Installation

ThreeSwift uses Swift Package Manager. Add the package to `Package.swift`:

```text
dependencies: [
    .package(url: "https://github.com/xquezme/three-swift-metal.git", from: "0.1.0")
]
```

`0.1.0` has no tag yet. Use a branch or local checkout until the first release. Import `ThreeSwift` for the full API. Import one module, such as `ThreeMath`, when you need only that module.

## First scene

The same scene in Three.js, TypeScript, and ThreeSwift:

```js
import * as THREE from 'three';

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry = new THREE.BoxGeometry(1, 1, 1);
const material = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;

const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(1280, 720);
renderer.render(scene, camera);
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

const renderer: THREE.WebGLRenderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(1280, 720);
renderer.render(scene, camera);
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

    let renderer = MetalRenderer(canvas: canvas, parameters: .init(antialias: true))
    renderer.setSize(width: 1280, height: 720)
    renderer.render(scene, camera)
}
```

Constructor options use a `Parameters` struct passed as `parameters: .init(...)`. `MetalRenderer` replaces `WebGLRenderer`. It takes a `MetalCanvas`: a `CAMetalLayer` wrapper, an `MTKView` wrapper, or an `OffscreenMetalCanvas` for headless rendering. Angles use radians. Coordinates are right-handed and Y-up. Matrices are column-major.

## Main-actor rule

Each mutable reference object is `@MainActor`. This includes scene graph nodes, geometries, materials, textures, renderers, loaders, controls, and animation mixers. Mark functions and types that construct or change scene objects with `@MainActor`. Use `await MainActor.run { ... }` to switch to the main actor. Math value types such as `Vector3`, `Matrix4`, `Color`, and `MathUtils` are `Sendable` structs. They can cross isolation boundaries.

```js
function buildScene() {
  const scene = new THREE.Scene();
  const mesh = new THREE.Mesh(
    new THREE.BoxGeometry(1, 1, 1),
    new THREE.MeshStandardMaterial()
  );
  scene.add(mesh);
  return scene;
}
```

```swift
@MainActor
func buildScene() -> Scene {
    let scene = Scene()
    let mesh = Mesh(
        geometry: BoxGeometry(1, 1, 1),
        material: MeshStandardMaterial()
    )
    scene.add(mesh)
    return scene
}
```


## Products

`Package.swift` provides each module product and the `ThreeSwift` umbrella product. Import `ThreeSwift` for all stable modules, or import one module such as `ThreeMath`.
