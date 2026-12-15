---
title: "TSWFlow"
sidebar_label: "TSWFlow"
description: "Public class TSWFlow in ThreeSwift."
---

```swift title="Declaration"
public class TSWFlow: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithMesh:numberOfCurves:) public init(mesh: TSWObject3D, numberOfCurves: Int)
```

## Properties

### object3D

```swift title="Declaration"
@objc public var object3D: TSWObject3D
```

### numberOfCurves

```swift title="Declaration"
@objc public var numberOfCurves: Int
```

### curveLengths

```swift title="Declaration"
@objc public var curveLengths: [Float]
```

## Methods

### moveAlongCurve

```swift title="Declaration"
@objc(moveAlongCurve:) public func moveAlongCurve(_ amount: Float)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWCurveModifier.swift` and module `ThreeSwift`.

