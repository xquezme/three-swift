---
title: "TSWCubeCamera"
sidebar_label: "TSWCubeCamera"
description: "Public class TSWCubeCamera in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCubeCamera: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(near: Float, far: Float, renderTarget: TSWRenderTarget?)
```

### init (3)

```swift title="Declaration"
public convenience init(near: Float, far: Float)
```

## Properties

### renderTarget

```swift title="Declaration"
@objc public var renderTarget: TSWRenderTarget?
```

### coordinateSystem

```swift title="Declaration"
@objc public var coordinateSystem: NSNumber?
```

### activeMipmapLevel

```swift title="Declaration"
@objc public var activeMipmapLevel: Int
```

### onRender

```swift title="Declaration"
@objc public var onRender: ((TSWCubeCamera, TSWScene, TSWPerspectiveCamera, Int) -> Void)?
```

## Methods

### updateCoordinateSystem

```swift title="Declaration"
@objc public func updateCoordinateSystem()
```

### update

```swift title="Declaration"
public func update(_ scene: TSWScene)
```

### update (2)

```swift title="Declaration"
public func update(
    _ scene: TSWScene,
    renderHandler: @escaping (TSWScene, TSWPerspectiveCamera, Int) -> Void,
)
```

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/ObjC/TSWObjectFacades.swift` and module `ThreeSwift`.

