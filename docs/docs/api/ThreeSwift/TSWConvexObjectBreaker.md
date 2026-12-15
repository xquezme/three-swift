---
title: "TSWConvexObjectBreaker"
sidebar_label: "TSWConvexObjectBreaker"
description: "Public class TSWConvexObjectBreaker in ThreeSwift."
---

```swift title="Declaration"
public final class TSWConvexObjectBreaker: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMinSizeForBreak:smallDelta:) public init(minSizeForBreak: Float, smallDelta: Float)
```

## Properties

### minSizeForBreak

```swift title="Declaration"
@objc public var minSizeForBreak: Float
```

### smallDelta

```swift title="Declaration"
@objc public var smallDelta: Float
```

## Methods

### prepareBreakableObject

```swift title="Declaration"
@objc(prepareBreakableObject:mass:velocity:angularVelocity:breakable:) public func prepareBreakableObject(
    _ object: TSWObject3D,
    mass: Float,
    velocity: TSWVector3,
    angularVelocity: TSWVector3,
    breakable: Bool,
)
```

### subdivideByImpact

```swift title="Declaration"
public func subdivideByImpact(
    _ object: TSWMesh,
    pointOfImpact: TSWVector3,
    normal: TSWVector3,
    maxRadialIterations: Int,
    maxRandomIterations: Int,
) -> [TSWMesh]
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWConvexObjectBreaker.swift` and module `ThreeSwift`.

