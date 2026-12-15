---
title: "ShaderStorageBuffer"
sidebar_label: "ShaderStorageBuffer"
description: "A storage buffer block declared by a shader."
---

```swift title="Declaration"
public struct ShaderStorageBuffer: Equatable, Sendable
```

A storage buffer block declared by a shader.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The instance name of the storage buffer.

### binding

```swift title="Declaration"
public let binding: Int
```

The Metal buffer binding index.

Defined in `Packages/ThreeFoundation/Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

