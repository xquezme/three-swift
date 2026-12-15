---
title: "TSWColladaLoader"
sidebar_label: "TSWColladaLoader"
description: "Public class TSWColladaLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWColladaLoader: NSObject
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
    onLoad: @escaping (TSWColladaResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWColladaResult?
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaders.swift` and module `ThreeSwift`.

