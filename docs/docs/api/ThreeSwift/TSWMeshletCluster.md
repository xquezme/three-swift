---
title: "TSWMeshletCluster"
sidebar_label: "TSWMeshletCluster"
description: "Public class TSWMeshletCluster in ThreeSwift."
---

```swift title="Declaration"
public class TSWMeshletCluster: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    triangleStart: Int,
    triangleCount: Int,
    vertexIndices: [UInt32],
    center: TSWVector3,
    radius: Float,
    coneAxis: TSWVector3,
    coneCutoff: Float,
    backfaceRatio: Float,
)
```

## Properties

### triangleStart

```swift title="Declaration"
@objc public var triangleStart: Int
```

### triangleCount

```swift title="Declaration"
@objc public var triangleCount: Int
```

### vertexIndices

```swift title="Declaration"
@objc public var vertexIndices: [UInt32]
```

### center

```swift title="Declaration"
@objc public var center: TSWVector3
```

### radius

```swift title="Declaration"
@objc public var radius: Float
```

### coneAxis

```swift title="Declaration"
@objc public var coneAxis: TSWVector3
```

### coneCutoff

```swift title="Declaration"
@objc public var coneCutoff: Float
```

### backfaceRatio

```swift title="Declaration"
@objc public var backfaceRatio: Float
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades2.swift` and module `ThreeSwift`.

