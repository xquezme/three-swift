---
title: "GTAOShader"
sidebar_label: "GTAOShader"
description: "The GTAOShader shader definition for ShaderPass."
---

```swift title="Declaration"
public struct GTAOShader: Sendable
```

The GTAOShader shader definition for `ShaderPass`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "GTAOShader",
    defines: [String: String]? = nil,
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = GTAOShader.defaultVertexShader,
    fragmentShader: String = GTAOShader.defaultFragmentShader,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### defines

```swift title="Declaration"
public var defines: [String: String]
```

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = #"""
    varying vec2 vUv;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = #"""
    precision highp sampler2D;
```

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

## Methods

### magicSquareNoise

```swift title="Declaration"
public static func magicSquareNoise(size: Int = 5) -> DataTexture
```

Generates a repeat-wrapped noise texture from a magic square angle sequence.

```js
const noise = generateMagicSquareNoise( 5 );
```

```swift
let noise = GTAOShader.magicSquareNoise(size: 5)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/Shaders/GTAOShader.swift` and module `ThreePostprocessing`.

