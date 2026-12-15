---
title: "TSWVTKLoader"
sidebar_label: "TSWVTKLoader"
description: "Public class TSWVTKLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWVTKLoader: NSObject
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

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWVTKLoader.swift` and module `ThreeSwift`.

