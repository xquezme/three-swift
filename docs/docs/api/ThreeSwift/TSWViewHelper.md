---
title: "TSWViewHelper"
sidebar_label: "TSWViewHelper"
description: "Public class TSWViewHelper in ThreeSwift."
---

```swift title="Declaration"
public final class TSWViewHelper: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCamera:) public init(camera: TSWPerspectiveCamera)
```

## Properties

### isViewHelper

```swift title="Declaration"
@objc public var isViewHelper: Bool
```

### animating

```swift title="Declaration"
@objc public var animating: Bool
```

### labelFont

```swift title="Declaration"
@objc public var labelFont: String
```

### labelRadius

```swift title="Declaration"
@objc public var labelRadius: Float
```

## Methods

### setLabels

```swift title="Declaration"
@objc(setLabelsX:y:z:) public func setLabels(_ x: String, _ y: String, _ z: String)
```

### setLabelStyle

```swift title="Declaration"
@objc(setLabelStyleFont:color:radius:) public func setLabelStyle(font: String, color: TSWColor, radius: Float)
```

### handleClick

```swift title="Declaration"
@objc(handleClickX:y:) public func handleClick(_ x: Float, _ y: Float) -> Bool
```

### update

```swift title="Declaration"
@objc(updateDelta:) public func update(delta: Float)
```

### render

```swift title="Declaration"
@objc(renderWithRenderer:) public func render(renderer: TSWOffscreenRenderer)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWViewHelper.swift` and module `ThreeSwift`.

