---
title: "TSWGLTFLoader"
sidebar_label: "TSWGLTFLoader"
description: "Public class TSWGLTFLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWGLTFLoader: NSObject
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
    onLoad: @escaping (TSWGLTFResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
public func parseData(
    _ data: Data,
    path: String,
    onLoad: @escaping (TSWGLTFResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaders.swift` and module `ThreeSwift`.

