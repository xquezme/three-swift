---
title: "TSWVertexNode"
sidebar_label: "TSWVertexNode"
description: "Public class TSWVertexNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWVertexNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### point

```swift title="Declaration"
@objc public var point: TSWVector3
```

### prev

```swift title="Declaration"
@objc public var prev: TSWVertexNode?
```

### next

```swift title="Declaration"
@objc public var next: TSWVertexNode?
```

### face

```swift title="Declaration"
@objc public var face: TSWFace?
```

## Methods

### setPoint

```swift title="Declaration"
@objc(setPointX:y:z:) public func setPoint(x: Float, y: Float, z: Float)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWConvexHullAndProjector.swift` and module `ThreeSwift`.

