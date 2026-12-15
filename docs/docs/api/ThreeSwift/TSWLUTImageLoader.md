---
title: "TSWLUTImageLoader"
sidebar_label: "TSWLUTImageLoader"
description: "Public class TSWLUTImageLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWLUTImageLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### flip

```swift title="Declaration"
@objc public var flip: Bool
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWLUTImageResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
@objc(parseData:size:) public func parseData(_ data: [UInt8], size: Int) -> TSWLUTImageResult
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

