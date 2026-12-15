---
title: "TSWOutlinePass"
sidebar_label: "TSWOutlinePass"
description: "Public class TSWOutlinePass in ThreeSwift."
---

```swift title="Declaration"
public final class TSWOutlinePass: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithWidth:height:scene:camera:) public init(
    width: Float,
    height: Float,
    scene: TSWScene,
    camera: TSWPerspectiveCamera,
)
```

## Properties

### edgeStrength

```swift title="Declaration"
@objc public var edgeStrength: Float
```

### edgeThickness

```swift title="Declaration"
@objc public var edgeThickness: Float
```

### edgeGlow

```swift title="Declaration"
@objc public var edgeGlow: Float
```

### pulsePeriod

```swift title="Declaration"
@objc public var pulsePeriod: Float
```

### downSampleRatio

```swift title="Declaration"
@objc public var downSampleRatio: Float
```

### usePatternTexture

```swift title="Declaration"
@objc public var usePatternTexture: Bool
```

## Methods

### setSelectedObjects

```swift title="Declaration"
@objc(setSelectedObjects:) public func setSelectedObjects(_ objects: [TSWObject3D])
```

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: Int, height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWOutlinePass.swift` and module `ThreeSwift`.

