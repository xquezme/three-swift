---
title: "MetalPoint"
sidebar_label: "MetalPoint"
description: "A two-dimensional point in view or pixel coordinates."
---

```swift title="Declaration"
public struct MetalPoint: Sendable, Equatable, Hashable, Codable
```

A two-dimensional point in view or pixel coordinates.

```js
const point = new THREE.Vector2( 10, 20 );
```

```swift
let point = MetalPoint(x: 10, y: 20)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a point at the origin.

### init (2)

```swift title="Declaration"
public init(x: Float, y: Float)
```

Creates a point with the given coordinates.

## Properties

### x

```swift title="Declaration"
public var x: Float
```

The horizontal coordinate.

### y

```swift title="Declaration"
public var y: Float
```

The vertical coordinate.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Platform/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

