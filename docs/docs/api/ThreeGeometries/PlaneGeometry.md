---
title: "PlaneGeometry"
sidebar_label: "PlaneGeometry"
description: "A geometry for a plane."
---

```swift title="Declaration"
public final class PlaneGeometry: BufferGeometry
```

A geometry for a plane.

```js
const geometry = new THREE.PlaneGeometry( 1, 1 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00, side: THREE.DoubleSide } );
const plane = new THREE.Mesh( geometry, material );
scene.add( plane );
```

```swift
let geometry = PlaneGeometry(1, 1)
geometry.computeBoundingBox()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Properties

##### width

```swift title="Declaration"
public var width: Float
```

##### height

```swift title="Declaration"
public var height: Float
```

##### widthSegments

```swift title="Declaration"
public var widthSegments: Float
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: Float
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: Float = 1,
    _ height: Float = 1,
    _ widthSegments: Float = 1,
    _ heightSegments: Float = 1,
)
```

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> PlaneGeometry
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/Primitives/PlaneGeometry.swift` and module `ThreeGeometries`.

