---
title: "Volume"
sidebar_label: "Volume"
description: "Holds a 3D volume of scalar voxel data."
---

```swift title="Declaration"
public final class Volume
```

Holds a 3D volume of scalar voxel data.

```js
const volume = new Volume( xLength, yLength, zLength, 'uint8', buffer );
```

```swift
let volume = try Volume(xLength: 2, yLength: 2, zLength: 2, type: .uint8, data: TypedArray.uint8([0, 1, 2, 3, 4, 5, 6, 7]))
```

## Initializers

### init

```swift title="Declaration"
public init(
    xLength: Int,
    yLength: Int,
    zLength: Int,
    type: MathUtils.TypedArrayKind = .uint8,
    data: TypedArray,
) throws
```

## Properties

### xLength

```swift title="Declaration"
public let xLength: Int
```

### yLength

```swift title="Declaration"
public let yLength: Int
```

### zLength

```swift title="Declaration"
public let zLength: Int
```

### type

```swift title="Declaration"
public let type: MathUtils.TypedArrayKind
```

The voxel data type.

### data

```swift title="Declaration"
public var data: TypedArray
```

The voxel data.

### spacing

```swift title="Declaration"
public var spacing: [Float] = [1, 1, 1]
```

### offset

```swift title="Declaration"
public var offset: [Float] = [0, 0, 0]
```

### matrix

```swift title="Declaration"
public var matrix = Matrix3()
```

### inverseMatrix

```swift title="Declaration"
public var inverseMatrix = Matrix3()
```

### sliceList

```swift title="Declaration"
public var sliceList: [VolumeSlice] = []
```

### segmentation

```swift title="Declaration"
public var segmentation = false
```

### RASDimensions

```swift title="Declaration"
public var RASDimensions: [Float] = []
```

### min

```swift title="Declaration"
public var min: Float = 0
```

### max

```swift title="Declaration"
public var max: Float = 0
```

### lowerThreshold

```swift title="Declaration"
public var lowerThreshold: Float = -Float.infinity
```

### upperThreshold

```swift title="Declaration"
public var upperThreshold: Float = Float.infinity
```

## Methods

### getData

```swift title="Declaration"
public func getData(_ i: Int, _ j: Int, _ k: Int) -> Float
```

### access

```swift title="Declaration"
public func access(_ i: Int, _ j: Int, _ k: Int) -> Int
```

### reverseAccess

```swift title="Declaration"
public func reverseAccess(_ index: Int) -> [Int]
```

### map

```swift title="Declaration"
public func map(_ transform: (Float, Int) -> Float) -> Volume
```

### computeMinMax

```swift title="Declaration"
public func computeMinMax() -> [Float]
```

### extractSlice

```swift title="Declaration"
public func extractSlice(axis: VolumeAxis, index: Int) -> VolumeSlice
```

### repaintAllSlices

```swift title="Declaration"
public func repaintAllSlices()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Utilities/Volume.swift` and module `ThreeHelpers`.

