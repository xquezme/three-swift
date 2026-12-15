---
title: "Compatibility"
sidebar_label: "Compatibility"
description: "Compatibility capabilities queried through NodesHandler.hasCompatibility(_:)."
---

```swift title="Declaration"
public enum Compatibility: String, Sendable, CaseIterable
```

Compatibility capabilities queried through `NodesHandler.hasCompatibility(_:)`.

```js
const supported = renderer.hasCompatibility( THREE.Compatibility.TEXTURE_COMPARE );
```

```swift
let supported = handler.hasCompatibility(Compatibility.TEXTURE_COMPARE)
```

## Enumeration Cases

### textureCompare

```swift title="Declaration"
case textureCompare = "depthTextureCompare"
/// Three.js constant name for ``textureCompare``.
```

Depth texture comparison sampling.

## Properties

### TEXTURE_COMPARE

```swift title="Declaration"
public static let TEXTURE_COMPARE = Compatibility.textureCompare
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

