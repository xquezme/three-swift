---
title: "TSWAnaglyphEffect"
sidebar_label: "TSWAnaglyphEffect"
description: "Public class TSWAnaglyphEffect in ThreeSwift."
---

```swift title="Declaration"
public final class TSWAnaglyphEffect: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: TSWOffscreenRenderer, width: Int, height: Int)
```

## Properties

### colorMatrixLeft

```swift title="Declaration"
@objc public var colorMatrixLeft: [Float]
```

### colorMatrixRight

```swift title="Declaration"
@objc public var colorMatrixRight: [Float]
```

### eyeSep

```swift title="Declaration"
@objc public var eyeSep: Float
```

### planeDistance

```swift title="Declaration"
@objc public var planeDistance: Float
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

### render

```swift title="Declaration"
public func render(_ scene: TSWScene, camera: TSWPerspectiveCamera)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWAnaglyphEffect.swift` and module `ThreeSwift`.

