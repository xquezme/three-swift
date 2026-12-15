---
title: "RawShaderMaterial"
sidebar_label: "RawShaderMaterial"
description: "A material for custom shaders without built-in shader prefix injection."
---

```swift title="Declaration"
open class RawShaderMaterial: ShaderMaterial
```

A material for custom shaders without built-in shader prefix injection.

```js
const material = new THREE.RawShaderMaterial( { vertexShader, fragmentShader } );
```

```swift
let material = RawShaderMaterial(parameters: .init(vertexShader: vertexShader, fragmentShader: fragmentShader))
```

Defined in `Packages/ThreeRendering/Sources/ThreeMaterials/Core/RawShaderMaterial.swift` and module `ThreeMaterials`.

