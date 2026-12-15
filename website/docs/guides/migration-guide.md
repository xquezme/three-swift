---
title: Migration Guide
sidebar_label: Migration Guide
description: A step-by-step translation guide for moving three.js r187 code to ThreeSwift.
sidebar_position: 2
---
ThreeSwift keeps the three.js r187 class API so most code translates line by line. This guide walks through the translation surface in the order you usually touch it: imports, type names, parameter structs, math values, constants, the renderer, loaders, events, buffers, shaders, and concurrency. Defaults and units match three.js r187 unless a section notes a platform replacement.

## Migration skill

The repository ships a migration skill at `skills/threejs-to-three-swift/`. It collects a quick translation table, the full API mapping with per-type status, known platform differences, translation patterns, shader notes, and a troubleshooting checklist. See `skills/threejs-to-three-swift/INSTALL.md` for setup, and use the skill as the checklist for larger migrations. The per-type status column in `skills/threejs-to-three-swift/references/api-mapping.md` tells you what is ported and what is still planned.

## 1. Replace imports

Use `import ThreeSwift` for the umbrella module, or import a specific module such as `ThreeMath` when you only need math. The package has no JavaScript runtime; every class comes from the Swift package.

```js
import * as THREE from 'three';

const scene = new THREE.Scene();
const clock = new THREE.Clock();
```

```swift
import ThreeSwift

@MainActor
func makeScene() {
    let scene = Scene()
    let clock = Clock()
}
```

## 2. Keep class and method names

Type names stay the same (`Scene`, `Mesh`, `PerspectiveCamera`, `BufferGeometry`, `MeshStandardMaterial`, …). The `new` keyword disappears, and constructors that wrap a geometry and material use labeled arguments. Positional math initializers stay unlabeled, matching the three.js argument order.

```js
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const box = new THREE.Mesh(
  new THREE.BoxGeometry(1, 1, 1),
  new THREE.MeshNormalMaterial()
);
```

```swift
let camera = PerspectiveCamera(75, 16.0 / 9.0, 0.1, 1000)
let box = Mesh(
    geometry: BoxGeometry(1, 1, 1),
    material: MeshNormalMaterial()
)
```

Method base names stay the same. Methods that return `this` in three.js become `@discardableResult` mutating methods returning `Self`, so call chains can be translated without adding temporary variables. JS getters and setters become Swift properties, and JS `null` or `undefined` becomes an optional.

## 3. Translate parameters objects

JS option objects become nested `Parameters` structs passed with the `parameters:` label. Defaults are identical to three.js. Swift extensions may add labeled convenience initializers, but the translation surface consistently uses `parameters: .init(...)`.

```js
const material = new THREE.MeshStandardMaterial({
  color: 0x2194ce,
  roughness: 0.4,
  metalness: 0.1,
  transparent: true,
  opacity: 0.9,
});
```

```swift
let material = MeshStandardMaterial(parameters: .init(
    color: 0x2194ce,
    roughness: 0.4,
    metalness: 0.1,
    transparent: true,
    opacity: 0.9
))
```

## 4. Treat math as value types

`Vector3`, `Matrix4`, `Color`, `Quaternion`, `Euler`, and the other math types are `Sendable` structs backed by Float32 simd values. Assigning a vector copies it; it does not share a reference like a JS object. A `let` binding cannot be mutated, so use `var` for locals that change. Mutating methods return `Self` and are `@discardableResult`. To write a local vector back into a node, use `copy`:

```js
mesh.position.set(0, 1, 0);
mesh.position.add(new THREE.Vector3(1, 0, 0));
camera.position.z = 5;

const offset = new THREE.Vector3(1, 0, 0);
offset.add(new THREE.Vector3(0, 0, 1));
mesh.position.copy(offset);
```

```swift
mesh.position.set(0, 1, 0)
mesh.position.add(Vector3(1, 0, 0))
camera.position.z = 5

var offset = Vector3(1, 0, 0)
offset.add(Vector3(0, 0, 1))
mesh.position.copy(offset)
```

If you take a copy with `let a = mesh.position`, mutating `a` does not affect the node; mutate the owning property directly or call `mesh.position.copy(a)` after editing a `var`. Angles remain in radians; use `MathUtils.degToRad` and `MathUtils.radToDeg` when converting. Matrices stay column-major with the same `elements` order, and `applyMatrix4`/`applyQuaternion` mutate in place.

## 5. Map enums and constants

JS string and number constants become Swift enums plus top-level compatibility constants with the same names. Use whichever reads better; both refer to the same values.

```js
material.side = THREE.DoubleSide;
renderer.outputColorSpace = THREE.SRGBColorSpace;
texture.minFilter = THREE.LinearFilter;
```

```swift
material.side = DoubleSide      // or material.side = .double
renderer.outputColorSpace = SRGBColorSpace
texture.minFilter = LinearFilter
```

## 6. Replace WebGLRenderer with MetalRenderer

`WebGLRenderer` maps to `MetalRenderer`; `WebGPURenderer` maps to `NodeMetalRenderer`. Migration typealiases exist in `ThreeSwift` so old names compile, but new code should use the Metal names. `MetalRenderer` takes a `MetalCanvas` — a `CAMetalLayer` wrapper, an `MTKView` wrapper, or an `OffscreenMetalCanvas` — plus a `Parameters` struct. No DOM canvas or WebGL context type is involved.

```js
const canvas = document.querySelector('canvas');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setSize(1280, 720);
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.render(scene, camera);
```

```swift
@MainActor
func draw(canvas: CAMetalLayer, scene: Scene, camera: Camera) throws {
    let renderer = MetalRenderer(canvas: canvas, parameters: .init(antialias: true))
    renderer.setSize(width: 1280, height: 720)
    renderer.outputColorSpace = SRGBColorSpace
    renderer.render(scene, camera)
}
```

Platform differences in the renderer: `Line` and `LineSegments` primitives are 1 pixel wide (use `Line2` for thicker lines), maximum point size is device-dependent, `powerPreference` is ignored, and `forceContextLoss()` is a no-op because there is no WebGL context. `renderer.setAnimationLoop` is driven by a `CADisplayLink`-backed loop with an injectable scheduler for tests.

## 7. Await async loaders

Loaders that perform I/O are `async` in ThreeSwift. Prefer `try await loader.loadAsync(url)` and handle failures with `do`/`catch`; errors surface as `ThreeError.loader(String)` or a loader-specific error. The callback form `load(url:onLoad:onProgress:onError:)` remains available where the three.js API defines it, and loaders complete on the main actor. Native networking uses `URLSession`; `fetch` and `XMLHttpRequest` are not part of the Swift API.

```js
const gltf = await loader.loadAsync('models/duck.glb');
scene.add(gltf.scene);
```

```swift
@MainActor
func loadModel(_ loader: GLTFLoader, into scene: Scene) async {
    do {
        let gltf = try await loader.loadAsync("models/duck.glb")
        scene.add(gltf.scene)
    } catch {
        print("Failed to load model: \(error)")
    }
}
```

## 8. Register events with EventDispatcher

Event names keep the three.js names. `EventDispatcher` uses typed event names and closures: `addEventListener` returns a listener token, and `removeEventListener` removes it. Remove every closure you add; do not rely on the dispatcher outliving the subscriber.

```js
function onDispose(event) {
  // handle event
}
mesh.addEventListener('dispose', onDispose);
mesh.removeEventListener('dispose', onDispose);
```

```swift
let listener = mesh.addEventListener("dispose") { event in
    // handle event
}
mesh.removeEventListener("dispose", listener)
```

## 9. Convert arrays and buffer attributes

JavaScript typed arrays become Swift arrays or typed storage owned by `BufferAttribute`. The item size stays explicit, and `setAttribute`/`getAttribute` keep their three.js names. Geometry payloads are `Sendable` value types, so they can be prepared away from the main actor and handed back.

```js
const geometry = new THREE.BufferGeometry();
const positions = new Float32Array([
  0, 0, 0,
  1, 0, 0,
  0, 1, 0,
]);
geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3));
```

```swift
let geometry = BufferGeometry()
let positions: [Float] = [
    0, 0, 0,
    1, 0, 0,
    0, 1, 0,
]
geometry.setAttribute("position", BufferAttribute(positions, 3))
```

## 10. Translate shaders

Built-in materials cover most scenes; reach for a built-in material before touching GLSL. If you have `MeshBasicMaterial`, `MeshStandardMaterial`, or another built-in material, construct it with matching parameters and the renderer selects the built-in Metal shader variant.

### ShaderMaterial

`ShaderMaterial` and `RawShaderMaterial` accept the same GLSL uniforms and defines as three.js r187. The package includes a pure-Swift translator for the subset of GLSL ES 3.00 used by three.js shaders. Built-in uniforms such as `modelViewMatrix`, `projectionMatrix`, `position`, and `uv` keep their three.js names; `gl_FragColor`, `gl_FragData`, `texture2D`/`texture`, and varyings are translated to Metal equivalents. Precision qualifiers are ignored, and implicit integer/float conversions are made explicit. `onBeforeCompile` and `customProgramCacheKey` work as in three.js.

```js
const material = new THREE.ShaderMaterial({
  uniforms: {
    time: { value: 0 },
  },
  vertexShader: `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    }
  `,
  fragmentShader: `
    uniform float time;
    varying vec2 vUv;
    void main() {
      gl_FragColor = vec4(vUv, sin(time), 1.0);
    }
  `,
});
```

```swift
let material = ShaderMaterial(parameters: .init(
    uniforms: [
        "time": .init(value: 0),
    ],
    vertexShader: """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """,
    fragmentShader: """
        uniform float time;
        varying vec2 vUv;
        void main() {
            gl_FragColor = vec4(vUv, sin(time), 1.0);
        }
        """
))
```

Constructs outside the supported subset fail with a diagnostic carrying the source location and a caret snippet. Shader compile failures throw `ThreeError.shaderCompilation(material:defines:message:)`.

### MetalShaderMaterial

`MetalShaderMaterial` is the native escape hatch. It takes Metal Shading Language source plus a uniform dictionary, and is the right choice when a GLSL shader is outside the translator subset or when porting a shader by hand. Use the same color-management rules: uniform colors are linear-sRGB working space, sRGB textures are marked with `colorSpace = SRGBColorSpace`, and tone mapping and output color space are applied in the fragment epilogue unless `toneMapped = false`.

```js
const material = new THREE.ShaderMaterial({
  uniforms: {
    color: { value: new THREE.Color(0xff0000) },
  },
  vertexShader: `
    void main() {
      gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    }
  `,
  fragmentShader: `
    uniform vec3 color;
    void main() {
      gl_FragColor = vec4(color, 1.0);
    }
  `,
});
```

```swift
let material = MetalShaderMaterial(
    uniforms: ["color": Color(0xff0000)],
    vertexShader: """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
        };

        vertex VertexOut vertexMain(uint vertexID [[vertex_id]],
                                    constant float3 *positions [[buffer(0)]]) {
            VertexOut out;
            out.position = float4(positions[vertexID], 1.0);
            return out;
        }
        """,
    fragmentShader: """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
        };

        fragment float4 fragmentMain(VertexOut in [[stage_in]],
                                     constant float3 &color [[buffer(1)]]) {
            return float4(color, 1.0);
        }
        """
)
```

## 11. Account for strict concurrency

three.js runs on a single event loop and mutates scene objects from any callback. Swift 6 strict concurrency makes the isolation explicit: every mutable scene object is `@MainActor`, and pure math value types are `Sendable`. Build and mutate scenes inside `@MainActor` functions or types, or hop with `await MainActor.run { ... }`. Background work uses `nonisolated` functions or `Task.detached` over `Sendable` payloads, then applies results back on the main actor. Scene objects never leave the main actor.

```js
function configureMesh(mesh, scene) {
  mesh.position.set(0, 1, 0);
  scene.add(mesh);
}
```

```swift
@MainActor
func configureMesh(_ mesh: Mesh, in scene: Scene) {
    mesh.position.set(0, 1, 0)
    scene.add(mesh)
}

// Call from nonisolated code with:
// await MainActor.run { configureMesh(mesh, in: scene) }
```

The migration target has no DOM, WebGL, Web Audio, or WebXR APIs. Browser-only calls map to Apple-native equivalents or are not applicable: `HTMLCanvasElement`/`ImageBitmap`/`HTMLImageElement` map to `MetalCanvas`/`ImageSource`, `AudioContext` maps to `ThreeAudio` over AVFoundation, and video textures use `VideoTexture` over `AVPlayerItemVideoOutput`.

## Verification checklist

- Build the translated code with `swift build -Xswiftc -warnings-as-errors`.
- Confirm scene graph structure, property defaults, and units match the three.js snippet.
- Await every loader and handle errors with `do`/`catch`.
- Cover the translated behavior with a Swift Testing unit test or a snapshot.
- Remove all browser-only APIs (`document`, `window`, `HTMLCanvasElement`, `WebGL*`).
