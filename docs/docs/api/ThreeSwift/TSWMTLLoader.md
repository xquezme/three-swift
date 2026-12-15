---
title: "TSWMTLLoader"
sidebar_label: "TSWMTLLoader"
description: "Public class TSWMTLLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMTLLoader: NSObject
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
    onLoad: @escaping (TSWMaterialCreator) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWMaterialCreator
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaders.swift` and module `ThreeSwift`.

