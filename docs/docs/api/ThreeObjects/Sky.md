---
title: "Sky"
sidebar_label: "Sky"
description: "A Preetham sky dome for scene backgrounds."
---

```swift title="Declaration"
public final class Sky: Mesh
```

A Preetham sky dome for scene backgrounds.

```js
const sky = new Sky();
sky.scale.setScalar( 10000 );
scene.add( sky );
```

```swift
let sky = Sky()
sky.scale.setScalar(10000)
scene.add(sky)
```

Hide the sun disc before generating an environment map.

```js
sky.material.uniforms.showSunDisc.value = false;
```

```swift
sky.showSunDisc = 0
```

## Nested Types

### SkyShader

```swift title="Declaration"
public enum SkyShader: Sendable
```

The shader definition used by `Sky`.

#### Properties

##### name

```swift title="Declaration"
public static let name = "SkyShader"
```

The shader name.

##### uniforms

```swift title="Declaration"
public static var uniforms: [String: Uniform]
```

The default uniform values for the sky shader.

Each access returns new uniform objects.

##### vertexShader

```swift title="Declaration"
public static let vertexShader = #"""
```

The sky vertex shader source.

##### fragmentShader

```swift title="Declaration"
public static let fragmentShader = #"""
```

The sky fragment shader source.

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### isSky

```swift title="Declaration"
public let isSky = true
```

Whether this object is a sky dome. Always `true`.

### showSunDisc

```swift title="Declaration"
public var showSunDisc: Float
```

Whether the sun disc is visible in the sky shader.

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/Lights/Sky.swift` and module `ThreeObjects`.

