---
title: "TSWKMZLoader"
sidebar_label: "TSWKMZLoader"
description: "Public class TSWKMZLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWKMZLoader: NSObject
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
    onLoad: @escaping (TSWKMZResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWKMZResult
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

