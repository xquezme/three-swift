---
title: "TSWTextureLoader"
sidebar_label: "TSWTextureLoader"
description: "Public class TSWTextureLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWTextureLoader: NSObject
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
    onLoad: @escaping (TSWTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaders.swift` and module `ThreeSwift`.

