---
title: "TSWPCDLoader"
sidebar_label: "TSWPCDLoader"
description: "Public class TSWPCDLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWPCDLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### littleEndian

```swift title="Declaration"
@objc public var littleEndian: Bool
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWPoints) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWPoints
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

