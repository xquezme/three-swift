---
title: "TSWVXGINode"
sidebar_label: "TSWVXGINode"
description: "Public class TSWVXGINode in ThreeSwift."
---

```swift title="Declaration"
public class TSWVXGINode: NSObject
```

## Properties

### type

```swift title="Declaration"
@objc public static var type: String
```

### isNode

```swift title="Declaration"
@objc public var isNode: Bool
```

### scene

```swift title="Declaration"
@objc public var scene: TSWScene
```

### camera

```swift title="Declaration"
@objc public var camera: TSWCamera
```

### volume

```swift title="Declaration"
@objc public var volume: TSWVXGIVolume
```

### coneCount

```swift title="Declaration"
@objc public var coneCount: Int
```

### coneAngle

```swift title="Declaration"
@objc public var coneAngle: Float
```

### giIntensity

```swift title="Declaration"
@objc public var giIntensity: Float
```

### aoIntensity

```swift title="Declaration"
@objc public var aoIntensity: Float
```

### aoMinVisibility

```swift title="Declaration"
@objc public var aoMinVisibility: Float
```

### aoDistance

```swift title="Declaration"
@objc public var aoDistance: Float
```

### normalOffset

```swift title="Declaration"
@objc public var normalOffset: Float
```

### debug

```swift title="Declaration"
@objc public var debug: Int
```

### debugLevel

```swift title="Declaration"
@objc public var debugLevel: Float
```

### useTemporalFiltering

```swift title="Declaration"
@objc public var useTemporalFiltering: Bool
```

### outputSize

```swift title="Declaration"
@objc public var outputSize: TSWVector2
```

### frame

```swift title="Declaration"
@objc public var frame: Int
```

### bounces

```swift title="Declaration"
@objc public var bounces: Int
```

### directionalRadiance

```swift title="Declaration"
@objc public var directionalRadiance: Bool
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

### lightingNeedsUpdate

```swift title="Declaration"
@objc public var lightingNeedsUpdate: Bool
```

## Methods

### getAONode

```swift title="Declaration"
@objc(getAONode) public func getAONode() -> TSWVXGIPassTextureNode
```

### getGINode

```swift title="Declaration"
@objc(getGINode) public func getGINode() -> TSWVXGIPassTextureNode
```

### setSize

```swift title="Declaration"
@objc(setSize:height:) public func setSize(_ width: Int, _ height: Int)
```

### setSize2

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize2(width: Int, height: Int)
```

### evaluate

```swift title="Declaration"
@objc(evaluate:normal:sample:screenCoordinate:) public func evaluate(
    _ position: TSWVector3,
    _ normal: TSWVector3,
    sample: Float,
    screenCoordinate: TSWVector2?,
) -> TSWVXGISample
```

### evaluate2

```swift title="Declaration"
@objc(evaluatePosition:normal:sample:screenCoordinate:) public func evaluate2(
    position: TSWVector3,
    normal: TSWVector3,
    sample: Float,
    screenCoordinate: TSWVector2?,
) -> TSWVXGISample
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades4.swift` and module `ThreeSwift`.

