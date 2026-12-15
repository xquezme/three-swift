# Translation patterns

## Scenes and ownership

Scene objects are nonisolated mutable reference types. Mutate each object from one owner task. Use `@MainActor` only for platform views, lifecycle monitors, SwiftUI hosting views, and UI-bound Objective-C facades.

```swift
func buildScene() -> Scene {
    let scene = Scene()
    let mesh = Mesh(
        geometry: BoxGeometry(1, 1, 1),
        material: MeshStandardMaterial(parameters: .init(color: 0x00ff00))
    )
    scene.add(mesh)
    return scene
}
```

Capture `Sendable` snapshots such as `TransformSnapshot`, `BufferGeometrySnapshot`, or `BufferAttributeSnapshot` to pass scene state to another task.

```swift
let transform = object.transformSnapshot()
let snapshot = geometry.snapshot()
let task = Task {
    await process(transform, snapshot)
}
```

## Mutating vectors and matrices

Math types are `Sendable` structs, not references. A `let` vector cannot be mutated, and assigning a vector copies it. Mutating methods return `Self` and are `@discardableResult`, preserving Three.js call chains.

```js
mesh.position.set(0, 1, 0);
mesh.position.add(new THREE.Vector3(1, 0, 0));
```

```swift
mesh.position.set(0, 1, 0)
mesh.position.add(Vector3(1, 0, 0))
```

Use a local copy when the node property is read-only in context:

```swift
var position = mesh.position
position.set(0, 1, 0)
position.add(Vector3(1, 0, 0))
mesh.position = position
```

## Material parameters

JS constructor objects become nested `Parameters` structs; defaults are identical to Three.js.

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

## Enums and constants

Three.js integer/string constants map to Swift enums, with top-level compatibility constants available for line-by-line translations.

```js
material.side = THREE.DoubleSide;
renderer.outputColorSpace = THREE.SRGBColorSpace;
```

```swift
material.side = DoubleSide      // or material.side = .double
renderer.outputColorSpace = SRGBColorSpace
```

## Renderer

`WebGLRenderer` becomes `MetalRenderer`. The constructor takes a `MetalCanvas`: a `CAMetalLayer` wrapper, an `MTKView` wrapper, or an offscreen canvas.

```swift
func draw(canvas: CAMetalLayer) throws {
    let renderer = MetalRenderer(canvas: canvas, parameters: .init(antialias: true))
    renderer.setSize(width: 1280, height: 720)
    renderer.render(scene, camera)
}
```

Use one owner task for each renderer. Platform views keep their drawable access on the main thread.

## Typed results

Prefer generic APIs and annotate the result type. Do not add `Any` results to new APIs. Do not cast API results with `as!` or `as?` in examples, tests, or Objective-C facades. Use generic overloads such as `Loader.loadAsync`, `Loader.parse`, `BufferGeometry.getAttribute`, and `Cache.get`.

```swift
let geometry: BufferGeometry = try await loader.loadAsync("model.ply")
let position: BufferAttribute? = geometry.getAttribute("position")
let cached: Data? = Cache.get("mesh.bin", as: Data.self)
```

Use typed keys and enums instead of raw strings: `geometry.getAttribute(.position)`, `geometry.attributes[.normal]`, `mesh.type = .mesh`, and `material.type = .meshStandardMaterial`. Use `.custom("name")` for user-defined attribute, object, material, geometry, or curve names. Use typed option structs such as `LightProbeGridWebGLBakeOptions` and `VXGISceneCollectionOptions`. Use `object.animations(as: AnimationClip.self)` to filter attached clips. Use `frustum.intersectsObject(mesh)` or `mesh.intersectsFrustum(frustum)`.

## Loaders

Loaders that perform I/O are `async` in ThreeSwift. Annotate the result type to use the generic `loadAsync` overload. The callback form (`load(url:onLoad:onProgress:onError:)`) is also available where the Three.js API defines it.

```js
const gltf = await loader.loadAsync('models/duck.glb');
scene.add(gltf.scene);
```

```swift
let gltf: GLTF = try await loader.loadAsync("models/duck.glb")
scene.add(gltf.scene)
```

## Events

`EventDispatcher` uses typed event names and closures; listeners receive the event object and are removed with the same listener token.

```swift
let listener = mesh.addEventListener("dispose") { event in
    // handle event
}
```
