---
title: "TSWCubeTextureLoader"
sidebar_label: "TSWCubeTextureLoader"
description: "Public class TSWCubeTextureLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCubeTextureLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURLs

```swift title="Declaration"
public func loadURLs(
    _ urls: [String],
    onLoad: @escaping (TSWTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

