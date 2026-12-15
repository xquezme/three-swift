---
title: "TSWPLYLoader"
sidebar_label: "TSWPLYLoader"
description: "Public class TSWPLYLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWPLYLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWBufferGeometry) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
@objc(parseData:) public func parseData(_ data: Data) -> TSWBufferGeometry?
```

### parseText

```swift title="Declaration"
@objc(parseText:) public func parseText(_ text: String) -> TSWBufferGeometry?
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaders.swift` and module `ThreeSwift`.

