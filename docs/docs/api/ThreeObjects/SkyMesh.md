---
title: "SkyMesh"
sidebar_label: "SkyMesh"
description: "A node-style sky dome backed by the Sky shader and cloud uniforms."
---

```swift title="Declaration"
public final class SkyMesh: Mesh
```

A node-style sky dome backed by the `Sky` shader and cloud uniforms.

```js
const sky = new SkyMesh();
scene.add( sky );
```

```swift
let sky = SkyMesh()
scene.add(sky)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### isSky

```swift title="Declaration"
public let isSky: Bool = true
```

Whether this object is a sky dome.

### isSkyMesh

```swift title="Declaration"
public let isSkyMesh: Bool = true
```

Whether this object is the node-style sky mesh.

### turbidity

```swift title="Declaration"
public var turbidity: Float
```

The atmospheric turbidity.

### rayleigh

```swift title="Declaration"
public var rayleigh: Float
```

The Rayleigh scattering coefficient.

### mieCoefficient

```swift title="Declaration"
public var mieCoefficient: Float
```

The Mie scattering coefficient.

### mieDirectionalG

```swift title="Declaration"
public var mieDirectionalG: Float
```

The Mie directional scattering factor.

### sunPosition

```swift title="Declaration"
public var sunPosition: Vector3
```

The sun direction position.

### cloudScale

```swift title="Declaration"
public var cloudScale: Float
```

The cloud noise scale.

### cloudSpeed

```swift title="Declaration"
public var cloudSpeed: Float
```

The cloud animation speed.

### cloudCoverage

```swift title="Declaration"
public var cloudCoverage: Float
```

The cloud coverage threshold.

### cloudDensity

```swift title="Declaration"
public var cloudDensity: Float
```

The cloud density.

### cloudElevation

```swift title="Declaration"
public var cloudElevation: Float
```

The cloud elevation level.

### showSunDisc

```swift title="Declaration"
public var showSunDisc: Float
```

Whether the sun disc is visible.

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/Lights/SkyMesh.swift` and module `ThreeObjects`.

