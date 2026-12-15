---
title: "TSWOutlineEffect"
sidebar_label: "TSWOutlineEffect"
description: "Public class TSWOutlineEffect in ThreeSwift."
---

```swift title="Declaration"
public final class TSWOutlineEffect: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:) public init?(renderer: TSWOffscreenRenderer)
```

## Properties

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### autoClear

```swift title="Declaration"
@objc public var autoClear: Bool
```

### defaultThickness

```swift title="Declaration"
@objc public var defaultThickness: Float
```

### defaultAlpha

```swift title="Declaration"
@objc public var defaultAlpha: Float
```

### defaultKeepAlive

```swift title="Declaration"
@objc public var defaultKeepAlive: Bool
```

## Methods

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera)
```

### renderOutline

```swift title="Declaration"
@objc(renderOutlineScene:camera:) public func renderOutline(scene: TSWScene, camera: TSWPerspectiveCamera)
```

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWOutlineEffect.swift` and module `ThreeSwift`.

