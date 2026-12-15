---
name: threejs-to-three-swift
description: Translate Three.js r187 code into Three.swift (Swift + Metal).
---

# Three.js to Three.swift

Use this skill when asked to port Three.js (r187) code, scenes, materials, shaders, loaders, controls, or whole apps to Three.swift — the pure-Swift, Metal-only port in this repository.

## Quick translation table

| Three.js | Three.swift |
|---|---|
| `import * as THREE from 'three'` | `import ThreeSwift` |
| `new THREE.Scene()` | `Scene()` |
| `new THREE.PerspectiveCamera(fov, aspect, near, far)` | `PerspectiveCamera(fov, aspect, near, far)` |
| `new THREE.Mesh(geometry, material)` | `Mesh(geometry: geometry, material: material)` |
| `new THREE.BoxGeometry(1, 1, 1)` | `BoxGeometry(1, 1, 1)` |
| `new THREE.MeshStandardMaterial({ color: 0x00ff00 })` | `MeshStandardMaterial(parameters: .init(color: 0x00ff00))` |
| `new THREE.WebGLRenderer({ antialias: true })` | `MetalRenderer(parameters: .init(antialias: true))` |
| `new THREE.Color(0xff0000)` | `Color(0xff0000)` |
| `THREE.MathUtils.clamp(x, 0, 1)` | `MathUtils.clamp(x, 0, 1)` |
| `THREE.FrontSide` | `FrontSide` (or `.front`) |
| `camera.position.z = 5` | `camera.position.z = 5` |
| `renderer.render(scene, camera)` | `renderer.render(scene, camera)` |

Full mapping: [references/api-mapping.md](references/api-mapping.md).

## Translation workflow

1. Identify every `THREE.*` class and helper in the input.
2. Replace the import with `import ThreeSwift` (or the specific module, e.g. `import ThreeMath`).
3. Translate declarations line by line against the class-for-class API. Keep class names, property names, constructor argument order, defaults, and units (radians, Y-up, right-handed).
4. Wrap scene construction and mutation in `@MainActor` functions or types; every mutable scene object is main-actor isolated, math value types are `Sendable` structs.
5. Translate `new X(parametersObject)` as `X(parameters: .init(...))`, or use the labeled convenience initializer where one exists.
6. Convert synchronous browser loaders to `async` Swift calls when the loader API is async in ThreeSwift (see [references/patterns.md](references/patterns.md)).
7. Render a snapshot or a unit test to verify the translated scene before returning it.

## Rules to apply while translating

- Keep matrix element order column-major and multiply vectors with the same semantics as three.js (`applyMatrix4`, `applyQuaternion` mutate in place).
- JS methods that return `this` are `@discardableResult` mutating methods returning `Self`; chaining works, and `let` bindings cannot be mutated.
- `Vector3`, `Color`, `Matrix4`, etc. are value types. Assigning a vector copies it, unlike three.js object references. Use `mesh.position.copy(v)` to mutate a node's vector in place.
- JS numbers where the API expects radians stay radians; use `MathUtils.degToRad` when converting.
- Hex colors work (`Color(0x00ff00)`); three.js color-management rules apply (working space linear-sRGB).
- Event listeners use the typed `EventDispatcher` API; remove closures you add.
- Never reintroduce `WebGLRenderer`; use `MetalRenderer` (a migration typealias may exist for compatibility).

## Shaders

Built-in materials cover most ports without touching GLSL. When the input uses `ShaderMaterial` or `RawShaderMaterial`, see [references/shader-translation.md](references/shader-translation.md). Prefer built-in materials or `MetalShaderMaterial` (Metal Shading Language) when the GLSL uses constructs outside the supported subset.

## Verification checklist

- [ ] The translated file compiles with `swift build -Xswiftc -warnings-as-errors`.
- [ ] Scene graph and property defaults match the original three.js snippet.
- [ ] Loaders are awaited; errors handled with `do/catch`.
- [ ] A unit test or snapshot covers the translated behavior.
- [ ] No browser-only APIs (`document`, `window`, `HTMLCanvasElement`, `WebGL*`) remain.

## Install

See [INSTALL.md](INSTALL.md) for copying this skill into your coding agent.
