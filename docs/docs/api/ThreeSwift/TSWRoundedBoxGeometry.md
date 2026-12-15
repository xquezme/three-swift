---
title: "TSWRoundedBoxGeometry"
sidebar_label: "TSWRoundedBoxGeometry"
description: "Public class TSWRoundedBoxGeometry in ThreeSwift."
---

```swift title="Declaration"
public final class TSWRoundedBoxGeometry: TSWGeometry
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public init(width: Float, height: Float, depth: Float, segments: Int, radius: Float)
```

### init (3)

```swift title="Declaration"
public convenience init(width: Float, height: Float, depth: Float)
```

## Properties

### width

```swift title="Declaration"
@objc public var width: Float
```

### height

```swift title="Declaration"
@objc public var height: Float
```

### depth

```swift title="Declaration"
@objc public var depth: Float
```

### segments

```swift title="Declaration"
@objc public var segments: Int
```

### radius

```swift title="Declaration"
@objc public var radius: Float
```

## Methods

### fromJSON

```swift title="Declaration"
public static func fromJSON(_ data: [String: Any]) -> TSWRoundedBoxGeometry
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/ObjC/TSWGeometryFacades.swift` and module `ThreeSwift`.

