# Known differences from Three.js

ThreeSwift keeps Three.js class names, defaults, mutability, and behavior where Swift and Apple platforms allow it. These differences apply to translations.

- **Metal only.** `MetalRenderer` is the only renderer. There are no WebGL, WebGPU, CSS, or SVG renderer types and no migration typealiases. Enable the `ObjC` package trait to compile the built-in Objective-C facades into `ThreeSwift`.
- **Single-owner scene graph.** Mutable reference objects are nonisolated single-owner types. Value types and snapshots are `Sendable`. Mutate each object from one owner task, and use `Mutex` or an actor for shared mutable state. Platform views, lifecycle monitors, SwiftUI hosting views, and UI-bound Objective-C facades use `@MainActor`.
- **Typed math.** Vectors, matrices, colors, and quaternions use Float32 simd storage. Angles use radians. The frame is right-handed Y-up. Matrices are column-major.
- **Value semantics.** Math types copy on assignment. Mutating methods return `Self` and are `@discardableResult`. Use `copy` or assign the local value back to a node property.
- **Typed results.** Generic overloads return typed results. Annotate the result type, such as `let geometry: BufferGeometry = try await loader.loadAsync(url)` or `let position: BufferAttribute? = geometry.getAttribute("position")`. Use `Cache.get(key, as: Type.self)`, `Object3D.getObjectByProperty(_:_:)`, and typed option structs. Avoid `Any` in new APIs and casts in examples, tests, and Objective-C facades.
- **Typed render hooks.** `Object3D` and `Material` render callbacks take protocol-typed renderer, scene, camera, geometry, and material values. `Frustum` and `FrustumArray` conform to `FrustumVolume`, so `intersectsFrustum(_:)` accepts either directly.
- **Typed animation clips.** `Object3D.animations` stores `any Object3DAnimation`. Use `object.animations(as: AnimationClip.self)` to read clips of one type.
- **Typed asset names.** Geometry attribute names use `GeometryAttributeName`; object, material, geometry, and curve class names use `Object3DType`, `MaterialType`, `GeometryType`, and `CurveType`. String literals resolve to built-in cases or `custom(_:)`.
- **Typed euler arrays.** `Euler.fromArray` and `toArray` use `[Float]` components. Pass the order separately through the `order` parameter or the `Euler.order` property.
- **No force unwraps.** Do not use postfix `!`, `try!`, or implicitly unwrapped optionals. Use optional binding, `guard let`, `if let`, nil coalescing, or typed errors. In tests, use `try #require` for required values.
- **Async loaders.** Loaders expose generic `async` calls with typed results. Callback forms remain available where the Three.js API defines them.
- **Shader translation.** `ShaderMaterial` and `RawShaderMaterial` translate a supported GLSL ES 3.00 subset to MSL. Use `MetalShaderMaterial` for hand-written MSL. See `shader-translation.md`.
- **Coverage status.** Some Three.js features are reserved or planned. Check the status column in `api-mapping.md` before you translate a class.
- **Snapshots.** Golden images are recorded on macOS arm64. GPU rasterization and MSAA rounding differ across devices and OS versions. Record snapshots only locally.
