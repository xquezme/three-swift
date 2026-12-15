---
title: "TSWLightProbeGridWebGL"
sidebar_label: "TSWLightProbeGridWebGL"
description: "Public class TSWLightProbeGridWebGL in ThreeSwift."
---

```swift title="Declaration"
public final class TSWLightProbeGridWebGL: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(width: Float, height: Float, depth: Float, widthProbes: Int, heightProbes: Int, depthProbes: Int)
```

## Properties

### isLightProbeGrid

```swift title="Declaration"
@objc public var isLightProbeGrid: Bool
```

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

### priority

```swift title="Declaration"
@objc public var priority: Int
```

### resolutionX

```swift title="Declaration"
@objc public var resolutionX: Float
```

### resolutionY

```swift title="Declaration"
@objc public var resolutionY: Float
```

### resolutionZ

```swift title="Declaration"
@objc public var resolutionZ: Float
```

## Methods

### getProbePosition

```swift title="Declaration"
@objc(getProbePositionWithIx:iy:iz:) public func getProbePosition(
    _ ix: Int,
    _ iy: Int,
    _ iz: Int,
) -> TSWVector3
```

### updateBoundingBox

```swift title="Declaration"
@objc public func updateBoundingBox()
```

### bake

```swift title="Declaration"
@objc public func bake(renderer: TSWRenderer, scene: TSWScene) throws
```

### bake (2)

```swift title="Declaration"
@objc public func bake(
    renderer: TSWRenderer,
    scene: TSWScene,
    options: TSWLightProbeGridWebGLBakeOptions,
) throws
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWLightProbeGridWebGL.swift` and module `ThreeSwift`.

