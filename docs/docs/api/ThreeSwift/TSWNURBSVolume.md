---
title: "TSWNURBSVolume"
sidebar_label: "TSWNURBSVolume"
description: "Public class TSWNURBSVolume in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNURBSVolume: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithDegree1:degree2:degree3:knots1:knots2:knots3:controlPoints:) public init(
    degree1: Int,
    degree2: Int,
    degree3: Int,
    knots1: [Float],
    knots2: [Float],
    knots3: [Float],
    controlPoints: [[[TSWVector4]]],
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

### degree3

```swift title="Declaration"
@objc public var degree3: Int
```

## Methods

### getPoint

```swift title="Declaration"
@objc(getPointT1:t2:t3:) public func getPoint(_ t1: Float, _ t2: Float, _ t3: Float) -> TSWVector3
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWVolumeOctreeCurveFacades.swift` and module `ThreeSwift`.

