---
title: "TSWInstancedFlow"
sidebar_label: "TSWInstancedFlow"
description: "Public class TSWInstancedFlow in ThreeSwift."
---

```swift title="Declaration"
public final class TSWInstancedFlow: TSWFlow
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCount:curveCount:geometry:material:) public init(
    count: Int,
    curveCount: Int,
    geometry: TSWGeometry,
    material: TSWMaterial,
)
```

## Properties

### count

```swift title="Declaration"
@objc public var count: Int
```

## Methods

### offsets

```swift title="Declaration"
@objc public func offsets() -> [Float]
```

### whichCurve

```swift title="Declaration"
@objc public func whichCurve() -> [Int]
```

### writeChanges

```swift title="Declaration"
@objc(writeChanges:) public func writeChanges(_ index: Int)
```

### moveIndividualAlongCurve

```swift title="Declaration"
@objc(moveIndividualAlongCurve:offset:) public func moveIndividualAlongCurve(_ index: Int, offset: Float)
```

### setCurve

```swift title="Declaration"
@objc(setCurve:curveNo:) public func setCurve(_ index: Int, curveNo: Int)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWCurveModifier.swift` and module `ThreeSwift`.

