---
title: "TSWVolume"
sidebar_label: "TSWVolume"
description: "Public class TSWVolume in ThreeSwift."
---

```swift title="Declaration"
public final class TSWVolume: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithXLength:yLength:zLength:type:data:) public init?(
    xLength: Int,
    yLength: Int,
    zLength: Int,
    type: TSWTypedArrayKind,
    data: [UInt8],
)
```

## Properties

### type

```swift title="Declaration"
@objc public var type: TSWTypedArrayKind
```

### xLength

```swift title="Declaration"
@objc public var xLength: Int
```

### yLength

```swift title="Declaration"
@objc public var yLength: Int
```

### zLength

```swift title="Declaration"
@objc public var zLength: Int
```

### spacing

```swift title="Declaration"
@objc public var spacing: [Float]
```

### offset

```swift title="Declaration"
@objc public var offset: [Float]
```

### min

```swift title="Declaration"
@objc public var min: Float
```

### max

```swift title="Declaration"
@objc public var max: Float
```

### lowerThreshold

```swift title="Declaration"
@objc public var lowerThreshold: Float
```

### upperThreshold

```swift title="Declaration"
@objc public var upperThreshold: Float
```

## Methods

### getData

```swift title="Declaration"
@objc(getDataForI:j:k:) public func getData(_ i: Int, _ j: Int, _ k: Int) -> Float
```

### map

```swift title="Declaration"
@objc(map:) public func map(_ transform: @escaping (Float, Int) -> Float) -> TSWVolume?
```

### computeMinMax

```swift title="Declaration"
@objc public func computeMinMax() -> [Float]
```

### extractSlice

```swift title="Declaration"
@objc(extractSliceForAxis:index:) public func extractSlice(axis: TSWVolumeAxis, index: Int) -> TSWVolumeSlice
```

### repaintAllSlices

```swift title="Declaration"
@objc public func repaintAllSlices()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWVolumeOctreeCurveFacades.swift` and module `ThreeSwift`.

