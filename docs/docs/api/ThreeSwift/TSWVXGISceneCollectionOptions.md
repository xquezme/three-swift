---
title: "TSWVXGISceneCollectionOptions"
sidebar_label: "TSWVXGISceneCollectionOptions"
description: "Public class TSWVXGISceneCollectionOptions in ThreeSwift."
---

```swift title="Declaration"
public class TSWVXGISceneCollectionOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithBounds:layers:exclude:subVoxelSize:maxEdge:minOpacity:) public init(
    bounds: TSWBox3,
    layers: TSWLayers,
    exclude: [TSWObject3D],
    subVoxelSize: Float,
    maxEdge: Float,
    minOpacity: Float,
)
```

## Properties

### bounds

```swift title="Declaration"
@objc public var bounds: TSWBox3
```

### layers

```swift title="Declaration"
@objc public var layers: TSWLayers
```

### exclude

```swift title="Declaration"
@objc public var exclude: [TSWObject3D]
```

### subVoxelSize

```swift title="Declaration"
@objc public var subVoxelSize: Float
```

### maxEdge

```swift title="Declaration"
@objc public var maxEdge: Float
```

### minOpacity

```swift title="Declaration"
@objc public var minOpacity: Float
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades4.swift` and module `ThreeSwift`.

