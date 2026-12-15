---
title: "TSWVXGIVolume"
sidebar_label: "TSWVXGIVolume"
description: "Public class TSWVXGIVolume in ThreeSwift."
---

```swift title="Declaration"
public class TSWVXGIVolume: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithResolution:) public init(resolution: Int)
```

### init (3)

```swift title="Declaration"
@objc(initWithResolution2:) public init(_ resolution: Int)
```

## Properties

### resolution

```swift title="Declaration"
@objc public var resolution: Int
```

### bounds

```swift title="Declaration"
@objc public var bounds: TSWBox3
```

### worldBounds

```swift title="Declaration"
@objc public var worldBounds: TSWBox3
```

### layers

```swift title="Declaration"
@objc public var layers: TSWLayers
```

### bounces

```swift title="Declaration"
@objc public var bounces: Int
```

### minOpacity

```swift title="Declaration"
@objc public var minOpacity: Float
```

### directionalRadiance

```swift title="Declaration"
@objc public var directionalRadiance: Bool
```

### maxLights

```swift title="Declaration"
@objc public var maxLights: Int
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

### lightingNeedsUpdate

```swift title="Declaration"
@objc public var lightingNeedsUpdate: Bool
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: Float
```

### stepScale

```swift title="Declaration"
@objc public var stepScale: Float
```

### shadowConeAngle

```swift title="Declaration"
@objc public var shadowConeAngle: Float
```

### bounceConeAngle

```swift title="Declaration"
@objc public var bounceConeAngle: Float
```

### boundsMinNode

```swift title="Declaration"
@objc public var boundsMinNode: TSWVector3
```

### volumeSizeNode

```swift title="Declaration"
@objc public var volumeSizeNode: TSWVector3
```

### voxelSizeNode

```swift title="Declaration"
@objc public var voxelSizeNode: Float
```

### maxLevelNode

```swift title="Declaration"
@objc public var maxLevelNode: Float
```

### opacityNode

```swift title="Declaration"
@objc public var opacityNode: TSWVXGITexture3D
```

### radianceNode

```swift title="Declaration"
@objc public var radianceNode: TSWVXGITexture3D
```

### directionalNode

```swift title="Declaration"
@objc public var directionalNode: TSWVXGITexture3D
```

### directionalWidthNode

```swift title="Declaration"
@objc public var directionalWidthNode: Float
```

### traceDistanceNode

```swift title="Declaration"
@objc public var traceDistanceNode: Float
```

### gridSize

```swift title="Declaration"
@objc public var gridSize: TSWVector3
```

### levels

```swift title="Declaration"
@objc public var levels: Int
```

### voxelCount

```swift title="Declaration"
@objc public var voxelCount: Int
```

### isAllocated

```swift title="Declaration"
@objc public var isAllocated: Bool
```

### triangleCount

```swift title="Declaration"
@objc public var triangleCount: Int
```

### triangleData

```swift title="Declaration"
@objc public var triangleData: [Float]
```

### occupancy

```swift title="Declaration"
@objc public var occupancy: [UInt32]
```

### triangleIds

```swift title="Declaration"
@objc public var triangleIds: [UInt32]
```

### solidVoxels

```swift title="Declaration"
@objc public var solidVoxels: [UInt8]
```

## Methods

### update

```swift title="Declaration"
@objc(update:) public func update(_ scene: TSWScene)
```

### update2

```swift title="Declaration"
@objc(updateScene:) public func update2(scene: TSWScene)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades4.swift` and module `ThreeSwift`.

