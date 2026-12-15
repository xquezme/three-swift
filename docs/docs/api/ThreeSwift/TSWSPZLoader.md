---
title: "TSWSPZLoader"
sidebar_label: "TSWSPZLoader"
description: "Public class TSWSPZLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWSPZLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGeometry
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWGeometry) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWSPZLoader.swift` and module `ThreeSwift`.

