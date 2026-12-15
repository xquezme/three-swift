---
title: "TSWLut"
sidebar_label: "TSWLut"
description: "Public class TSWLut in ThreeSwift."
---

```swift title="Declaration"
public final class TSWLut: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithColorMap:count:) public init(colorMap: String, count: Int)
```

## Properties

### n

```swift title="Declaration"
@objc public var n: Int
```

### minV

```swift title="Declaration"
@objc public var minV: Float
```

### maxV

```swift title="Declaration"
@objc public var maxV: Float
```

### mapCount

```swift title="Declaration"
@objc public var mapCount: Int
```

## Methods

### getColor

```swift title="Declaration"
@objc(colorForAlpha:) public func getColor(_ alpha: Float) -> TSWColor
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/ObjC/TSWMathGeometryTextureFacades.swift` and module `ThreeSwift`.

