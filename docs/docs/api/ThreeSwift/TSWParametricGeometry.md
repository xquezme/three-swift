---
title: "TSWParametricGeometry"
sidebar_label: "TSWParametricGeometry"
description: "Public class TSWParametricGeometry in ThreeSwift."
---

```swift title="Declaration"
public final class TSWParametricGeometry: TSWGeometry
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public init(
    function: @escaping (Float, Float) -> TSWVector3,
    slices: Int,
    stacks: Int,
)
```

### init (3)

```swift title="Declaration"
public convenience init(function: @escaping (Float, Float) -> TSWVector3)
```

## Properties

### function

```swift title="Declaration"
@objc public var function: (Float, Float) -> TSWVector3
```

### slices

```swift title="Declaration"
@objc public var slices: Int
```

### stacks

```swift title="Declaration"
@objc public var stacks: Int
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/ObjC/TSWGeometryFacades.swift` and module `ThreeSwift`.

