---
title: "TSWSSRPass"
sidebar_label: "TSWSSRPass"
description: "Public class TSWSSRPass in ThreeSwift."
---

```swift title="Declaration"
public final class TSWSSRPass: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:scene:camera:width:height:) public init(
    renderer: TSWRenderer,
    scene: TSWScene,
    camera: TSWPerspectiveCamera,
    width: Int,
    height: Int,
)
```

## Properties

### opacity

```swift title="Declaration"
@objc public var opacity: Float
```

### outputRawValue

```swift title="Declaration"
@objc public var outputRawValue: Int
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: Float
```

### thickness

```swift title="Declaration"
@objc public var thickness: Float
```

### blur

```swift title="Declaration"
@objc public var blur: Bool
```

### bouncing

```swift title="Declaration"
@objc public var bouncing: Bool
```

### selective

```swift title="Declaration"
@objc public var selective: Bool
```

### resolutionScale

```swift title="Declaration"
@objc public var resolutionScale: Float
```

### selectedObjects

```swift title="Declaration"
@objc public var selectedObjects: [TSWObject3D]
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: Int, height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWSSRPass.swift` and module `ThreeSwift`.

