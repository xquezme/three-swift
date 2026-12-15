---
title: "TSWEXRHeader"
sidebar_label: "TSWEXRHeader"
description: "Public class TSWEXRHeader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWEXRHeader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    compression: TSWEXRHeaderCompression,
    dataWindow: TSWEXRHeaderBox,
    displayWindow: TSWEXRHeaderBox,
    channels: [TSWEXRHeaderChannel],
    lineOrder: TSWEXRHeaderLineOrder,
    pixelAspectRatio: Float,
    version: Int,
    spec: Int,
)
```

## Properties

### compression

```swift title="Declaration"
@objc public var compression: TSWEXRHeaderCompression
```

### dataWindow

```swift title="Declaration"
@objc public var dataWindow: TSWEXRHeaderBox
```

### displayWindow

```swift title="Declaration"
@objc public var displayWindow: TSWEXRHeaderBox
```

### channels

```swift title="Declaration"
@objc public var channels: [TSWEXRHeaderChannel]
```

### lineOrder

```swift title="Declaration"
@objc public var lineOrder: TSWEXRHeaderLineOrder
```

### pixelAspectRatio

```swift title="Declaration"
@objc public var pixelAspectRatio: Float
```

### version

```swift title="Declaration"
@objc public var version: Int
```

### spec

```swift title="Declaration"
@objc public var spec: Int
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades2.swift` and module `ThreeSwift`.

