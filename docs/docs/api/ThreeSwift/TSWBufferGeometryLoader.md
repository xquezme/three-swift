---
title: "TSWBufferGeometryLoader"
sidebar_label: "TSWBufferGeometryLoader"
description: "Public class TSWBufferGeometryLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWBufferGeometryLoader: NSObject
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

### parseJSON

```swift title="Declaration"
@objc(parseJSON:) public func parseJSON(_ json: [String: Any]) -> TSWBufferGeometry
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

