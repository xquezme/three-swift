---
title: "ShaderVarying"
sidebar_label: "ShaderVarying"
description: "A varying declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderVarying: Equatable, Sendable
```

A varying declared at the top of a GLSL shader.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The GLSL identifier of the varying.

### type

```swift title="Declaration"
public let type: ShaderValueType
```

The GLSL type of the varying.

### arrayCount

```swift title="Declaration"
public let arrayCount: Int
```

The array length of the varying declaration, or `1` for non-array varyings.

### interpolation

```swift title="Declaration"
public let interpolation: ShaderInterpolation
```

The interpolation mode of the varying.

### isInvariant

```swift title="Declaration"
public let isInvariant: Bool
```

Whether the varying is declared `invariant`.

Defined in `Packages/ThreeFoundation/Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

