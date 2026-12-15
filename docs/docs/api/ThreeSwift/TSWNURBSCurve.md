---
title: "TSWNURBSCurve"
sidebar_label: "TSWNURBSCurve"
description: "Public class TSWNURBSCurve in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNURBSCurve: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithDegree:knots:controlPoints:startKnot:endKnot:) public init(
    degree: Int,
    knots: [Float],
    controlPoints: [TSWVector4],
    startKnot: Int,
    endKnot: Int,
)
```

## Properties

### degree

```swift title="Declaration"
@objc public var degree: Int
```

### knots

```swift title="Declaration"
@objc public var knots: [Float]
```

### startKnot

```swift title="Declaration"
@objc public var startKnot: Int
```

### endKnot

```swift title="Declaration"
@objc public var endKnot: Int
```

### controlPointCount

```swift title="Declaration"
@objc public var controlPointCount: Int
```

## Methods

### getPoint

```swift title="Declaration"
@objc(getPointAt:) public func getPoint(_ t: Float) -> TSWVector3
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWVolumeOctreeCurveFacades.swift` and module `ThreeSwift`.

