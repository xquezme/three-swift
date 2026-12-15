---
title: "TSWShapePath"
sidebar_label: "TSWShapePath"
description: "Public class TSWShapePath in ThreeSwift."
---

```swift title="Declaration"
public final class TSWShapePath: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### subPathCount

```swift title="Declaration"
@objc public var subPathCount: Int
```

## Methods

### moveTo

```swift title="Declaration"
@objc(moveToX:y:) @discardableResult public func moveTo(_ x: Float, _ y: Float) -> TSWShapePath
```

### lineTo

```swift title="Declaration"
@objc(lineToX:y:) @discardableResult public func lineTo(_ x: Float, _ y: Float) -> TSWShapePath
```

### quadraticCurveTo

```swift title="Declaration"
public func quadraticCurveTo(_ cpx: Float, _ cpy: Float, _ x: Float, _ y: Float) -> TSWShapePath
```

### toShapes

```swift title="Declaration"
@objc(toShapes) public func toShapes() -> [TSWShape]
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWVolumeOctreeCurveFacades.swift` and module `ThreeSwift`.

