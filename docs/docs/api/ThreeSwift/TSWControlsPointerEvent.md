---
title: "TSWControlsPointerEvent"
sidebar_label: "TSWControlsPointerEvent"
description: "Public class TSWControlsPointerEvent in ThreeSwift."
---

```swift title="Declaration"
public final class TSWControlsPointerEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    pointerId: Int,
    pointerType: String,
    clientX: Float,
    clientY: Float,
    pageX: NSNumber?,
    pageY: NSNumber?,
    button: Int,
    buttons: Int,
    ctrlKey: Bool,
    metaKey: Bool,
    shiftKey: Bool,
    altKey: Bool,
    movementX: Float,
    movementY: Float,
)
```

## Properties

### pointerId

```swift title="Declaration"
@objc public var pointerId: Int
```

### pointerType

```swift title="Declaration"
@objc public var pointerType: String
```

### clientX

```swift title="Declaration"
@objc public var clientX: Float
```

### clientY

```swift title="Declaration"
@objc public var clientY: Float
```

### pageX

```swift title="Declaration"
@objc public var pageX: Float
```

### pageY

```swift title="Declaration"
@objc public var pageY: Float
```

### button

```swift title="Declaration"
@objc public var button: Int
```

### buttons

```swift title="Declaration"
@objc public var buttons: Int
```

### ctrlKey

```swift title="Declaration"
@objc public var ctrlKey: Bool
```

### metaKey

```swift title="Declaration"
@objc public var metaKey: Bool
```

### shiftKey

```swift title="Declaration"
@objc public var shiftKey: Bool
```

### altKey

```swift title="Declaration"
@objc public var altKey: Bool
```

### movementX

```swift title="Declaration"
@objc public var movementX: Float
```

### movementY

```swift title="Declaration"
@objc public var movementY: Float
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWTextureControlsFacades.swift` and module `ThreeSwift`.

