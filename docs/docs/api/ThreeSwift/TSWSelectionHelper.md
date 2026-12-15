---
title: "TSWSelectionHelper"
sidebar_label: "TSWSelectionHelper"
description: "Public class TSWSelectionHelper in ThreeSwift."
---

```swift title="Declaration"
public final class TSWSelectionHelper: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:cssClassName:) public init?(renderer: TSWOffscreenRenderer, cssClassName: String)
```

## Properties

### isDown

```swift title="Declaration"
@objc public var isDown: Bool
```

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### startPoint

```swift title="Declaration"
@objc public var startPoint: TSWVector2
```

## Methods

### onSelectStart

```swift title="Declaration"
@objc(onSelectStartX:y:) public func onSelectStart(_ x: Float, _ y: Float)
```

### onSelectMove

```swift title="Declaration"
@objc(onSelectMoveX:y:) public func onSelectMove(_ x: Float, _ y: Float)
```

### onSelectEnd

```swift title="Declaration"
@objc public func onSelectEnd()
```

### selectionRect

```swift title="Declaration"
@objc public func selectionRect() -> [Float]
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWSelectionHelper.swift` and module `ThreeSwift`.

