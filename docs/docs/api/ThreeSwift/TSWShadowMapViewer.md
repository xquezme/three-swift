---
title: "TSWShadowMapViewer"
sidebar_label: "TSWShadowMapViewer"
description: "Public class TSWShadowMapViewer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWShadowMapViewer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithLight:viewportWidth:viewportHeight:) public init(
    light: TSWObject3D,
    viewportWidth: Float,
    viewportHeight: Float,
)
```

## Properties

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### viewportWidth

```swift title="Declaration"
@objc public var viewportWidth: Float
```

### viewportHeight

```swift title="Declaration"
@objc public var viewportHeight: Float
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: Float, height: Float)
```

### setPosition

```swift title="Declaration"
@objc(setPositionX:y:) public func setPosition(x: Float, y: Float)
```

### update

```swift title="Declaration"
@objc public func update()
```

### updateForWindowResize

```swift title="Declaration"
@objc(updateForWindowResizeWidth:height:) public func updateForWindowResize(width: Float, height: Float)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWVolumeOctreeCurveFacades.swift` and module `ThreeSwift`.

