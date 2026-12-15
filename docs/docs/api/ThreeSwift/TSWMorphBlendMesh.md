---
title: "TSWMorphBlendMesh"
sidebar_label: "TSWMorphBlendMesh"
description: "Public class TSWMorphBlendMesh in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMorphBlendMesh: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### firstAnimation

```swift title="Declaration"
@objc public var firstAnimation: String?
```

## Methods

### createAnimation

```swift title="Declaration"
@objc(createAnimation:start:end:fps:) public func createAnimation(
    _ name: String,
    start: Int,
    end: Int,
    fps: Float,
)
```

### autoCreateAnimations

```swift title="Declaration"
@objc(autoCreateAnimations:) public func autoCreateAnimations(_ fps: Float)
```

### setAnimationDirectionForward

```swift title="Declaration"
@objc public func setAnimationDirectionForward(_ name: String)
```

### setAnimationDirectionBackward

```swift title="Declaration"
@objc public func setAnimationDirectionBackward(_ name: String)
```

### setAnimationFPS

```swift title="Declaration"
@objc(setAnimationFPS:to:) public func setAnimationFPS(_ name: String, _ fps: Float)
```

### setAnimationDuration

```swift title="Declaration"
@objc(setAnimationDuration:to:) public func setAnimationDuration(_ name: String, _ duration: Float)
```

### setAnimationWeight

```swift title="Declaration"
@objc(setAnimationWeight:to:) public func setAnimationWeight(_ name: String, _ weight: Float)
```

### setAnimationTime

```swift title="Declaration"
@objc(setAnimationTime:to:) public func setAnimationTime(_ name: String, _ time: Float)
```

### getAnimationTime

```swift title="Declaration"
@objc public func getAnimationTime(_ name: String) -> Float
```

### getAnimationDuration

```swift title="Declaration"
@objc public func getAnimationDuration(_ name: String) -> Float
```

### playAnimation

```swift title="Declaration"
@objc public func playAnimation(_ name: String)
```

### stopAnimation

```swift title="Declaration"
@objc public func stopAnimation(_ name: String)
```

### update

```swift title="Declaration"
@objc public func update(_ delta: Float)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelpers.swift` and module `ThreeSwift`.

