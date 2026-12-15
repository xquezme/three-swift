---
title: "TSWUltraHDRLoader"
sidebar_label: "TSWUltraHDRLoader"
description: "Public class TSWUltraHDRLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWUltraHDRLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: Int
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTexture
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWDataTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWUltraHDRLoader.swift` and module `ThreeSwift`.

