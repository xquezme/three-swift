---
title: "TSWNURBSSurface"
sidebar_label: "TSWNURBSSurface"
description: "Public class TSWNURBSSurface in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNURBSSurface: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithDegree1:degree2:knots1:knots2:controlPoints:) public init(
    degree1: Int,
    degree2: Int,
    knots1: [Float],
    knots2: [Float],
    controlPoints: [[TSWVector4]],
)
```

## Properties

### degree1

```swift title="Declaration"
@objc public var degree1: Int
```

### degree2

```swift title="Declaration"
@objc public var degree2: Int
```

## Methods

### getPoint

```swift title="Declaration"
@objc(getPointT1:t2:) public func getPoint(_ t1: Float, _ t2: Float) -> TSWVector3
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWVolumeOctreeCurveFacades.swift` and module `ThreeSwift`.

