---
title: "TSWCGContextCanvas"
sidebar_label: "TSWCGContextCanvas"
description: "Public class TSWCGContextCanvas in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCGContextCanvas: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(width: Int, height: Int)
```

## Properties

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### cgImage

```swift title="Declaration"
@objc public var cgImage: CGImage?
```

## Methods

### clear

```swift title="Declaration"
@objc public func clear()
```

### withContext

```swift title="Declaration"
@objc public func withContext(_ body: (CGContext) -> Void)
```

### fill

```swift title="Declaration"
public func fill(red: Float, green: Float, blue: Float, alpha: Float)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWTextureControlsFacades.swift` and module `ThreeSwift`.

