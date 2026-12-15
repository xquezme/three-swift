---
title: "TSWRenderPixelatedPass"
sidebar_label: "TSWRenderPixelatedPass"
description: "Public class TSWRenderPixelatedPass in ThreeSwift."
---

```swift title="Declaration"
public final class TSWRenderPixelatedPass: TSWPass
```

## Initializers

### init

```swift title="Declaration"
public init(
    pixelSize: Float,
    scene: TSWScene,
    camera: TSWObject3D,
    normalEdgeStrength: Float,
    depthEdgeStrength: Float,
)
```

### init (2)

```swift title="Declaration"
public convenience init(pixelSize: Float, scene: TSWScene, camera: TSWObject3D)
```

## Properties

### pixelSize

```swift title="Declaration"
@objc public var pixelSize: Float
```

### scene

```swift title="Declaration"
@objc public var scene: TSWScene
```

### camera

```swift title="Declaration"
@objc public var camera: TSWCamera
```

### normalEdgeStrength

```swift title="Declaration"
@objc public var normalEdgeStrength: Float
```

### depthEdgeStrength

```swift title="Declaration"
@objc public var depthEdgeStrength: Float
```

### renderPass

```swift title="Declaration"
@objc public var renderPass: TSWPass
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWAnimationPostEffectsFacades.swift` and module `ThreeSwift`.

