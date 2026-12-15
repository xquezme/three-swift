---
title: "ShaderWorkgroupSize"
sidebar_label: "ShaderWorkgroupSize"
description: "The local workgroup size declared by a compute shader."
---

```swift title="Declaration"
public struct ShaderWorkgroupSize: Equatable, Sendable
```

The local workgroup size declared by a compute shader.

## Properties

### x

```swift title="Declaration"
public let x: Int
```

The number of workgroup invocations in x.

### y

```swift title="Declaration"
public let y: Int
```

The number of workgroup invocations in y.

### z

```swift title="Declaration"
public let z: Int
```

The number of workgroup invocations in z.

Defined in `Packages/ThreeFoundation/Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

