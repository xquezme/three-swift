---
title: "TSWKSPLATLoader"
sidebar_label: "TSWKSPLATLoader"
description: "Public class TSWKSPLATLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWKSPLATLoader: NSObject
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

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaders.swift` and module `ThreeSwift`.

