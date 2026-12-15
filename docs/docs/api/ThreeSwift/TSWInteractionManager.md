---
title: "TSWInteractionManager"
sidebar_label: "TSWInteractionManager"
description: "Public class TSWInteractionManager in ThreeSwift."
---

```swift title="Declaration"
public final class TSWInteractionManager: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### objectCount

```swift title="Declaration"
@objc public var objectCount: Int
```

## Methods

### add

```swift title="Declaration"
@objc(add:) public func add(_ object: TSWObject3D)
```

### remove

```swift title="Declaration"
@objc(remove:) public func remove(_ object: TSWObject3D)
```

### connect

```swift title="Declaration"
@objc(connectWithRenderer:camera:) public func connect(
    renderer: TSWOffscreenRenderer,
    camera: TSWPerspectiveCamera,
)
```

### setViewport

```swift title="Declaration"
@objc(setViewportWidth:height:) public func setViewport(width: Float, height: Float)
```

### update

```swift title="Declaration"
@objc public func update()
```

### disconnect

```swift title="Declaration"
@objc public func disconnect()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWInteractionManager.swift` and module `ThreeSwift`.

