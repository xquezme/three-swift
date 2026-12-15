---
title: "UniformsLib"
sidebar_label: "UniformsLib"
description: "Shared uniform definitions used by Three.js built-in shader programs."
---

```swift title="Declaration"
public enum UniformsLib: Sendable
```

Shared uniform definitions used by Three.js built-in shader programs.

The values mirror the GLSL uniform library names. ThreeSwift's Metal shader
pipeline packs the same data into typed uniform structs, and these groups are
available for custom material translation and tooling.

```js
const uniforms = THREE.UniformsUtils.clone( THREE.UniformsLib.common );
```

```swift
let uniforms = UniformsUtils.cloneUniforms(UniformsLib.common)
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Uniforms/UniformsLib.swift` and module `ThreeCore`.

