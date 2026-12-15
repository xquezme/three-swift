---
title: Getting Started
sidebar_label: Getting Started
description: Requirements, installation, a first scene, the main-actor rule, and snapshot testing for ThreeSwift.
sidebar_position: 1
---
ThreeSwift is a port of three.js r187 to Swift, rendered only with Metal. It targets Apple platforms with iOS and macOS as first-class supported platforms, plus tvOS and visionOS, keeping the three.js class API — `Scene`, `Mesh`, `PerspectiveCamera`, mutable properties — and adding Swift value-type math and an optional result-builder layer. This article covers requirements, installation, a first scene, the main-actor rule, and how to verify rendering changes with snapshots.

## Requirements

- iOS 18+ and macOS 15+ as first-class supported platforms, with tvOS 18+ and visionOS 2+ also declared by the package
- Swift 6.2+ / Xcode 26+ (developed with Swift 6.4, Xcode 27.1)
- A Metal-capable device for rendering and snapshot tests

## Installation

ThreeSwift is distributed through Swift Package Manager only. Add the package to your `Package.swift`:

```text
dependencies: [
    .package(url: "https://github.com/xquezme/three-swift-metal.git", from: "0.1.0")
]
```

Version `0.1.0` has not been tagged yet; point the dependency at a branch or local checkout until the first release. Then import `ThreeSwift` for the full API, or a single module such as `ThreeMath` when you only need math.

## First scene

The same scene in three.js and ThreeSwift:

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

The constructor options object becomes a nested `Parameters` struct passed as `parameters: .init(...)`. `WebGLRenderer` becomes `MetalRenderer`, which takes a `MetalCanvas`: a `CAMetalLayer` wrapper, an `MTKView` wrapper, or an `OffscreenMetalCanvas` for headless rendering. Geometry math and positions are in radians, right-handed coordinates, Y-up, column-major matrices.

## Main-actor rule

Every mutable reference object in ThreeSwift is `@MainActor`: scene graph nodes, geometries, materials, textures, renderers, loaders, controls, and animation mixers. Mark functions and types that construct or mutate scene objects with `@MainActor`, or hop with `await MainActor.run { ... }`. Math value types (`Vector3`, `Matrix4`, `Color`, `MathUtils`) are `Sendable` structs and can cross isolation boundaries freely.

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

## Run a snapshot

Rendering changes are verified with snapshot tests from the in-house `ThreeSnapshotTesting` product. Record goldens locally with `THREE_SWIFT_SNAPSHOT_RECORD=1`, review every changed PNG under `Tests/__Snapshots__/<TestModule>/<TestFile>/`, then run the test without record mode.

```bash
THREE_SWIFT_SNAPSHOT_RECORD=1 swift test --filter <SuiteName>
swift test --filter <SuiteName>
```

Record mode is for local development with the macOS SwiftPM test target; CI never records; with `CI` set, record mode throws `SnapshotError.recordingOnCI`. Failed comparisons write `-actual.png`, `-diff.png`, and `-report.txt` under `.build/snapshot-diffs/<module>/<fileStem>/`. Set `THREE_SWIFT_REQUIRE_METAL=1` in CI to make a missing Metal device fail instead of skipping. The `MetalSnapshot.render(scene:camera:...)` helper drives `OffscreenMetalCanvas`, `MetalRenderer`, and readback into `SnapshotBitmap`; the bitmap comparator, PNG codec, and snapshot store are in the same product.

## Current implementation status

`Package.swift` exposes the individual module products together with the `ThreeSwift` umbrella product that re-exports them. Import `ThreeSwift` for the full API, or a single module such as `ThreeMath` when you only need part of it. All module products in the table are available; remaining gaps against three.js are tracked in the coverage manifests and the migration skill's API mapping.
