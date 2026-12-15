---
title: "TSWLUT3dlLoader"
sidebar_label: "TSWLUT3dlLoader"
description: "Public class TSWLUT3dlLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWLUT3dlLoader: NSObject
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

### setType

```swift title="Declaration"
@objc(setTypeWithValue:) @discardableResult public func setType(_ type: Int) -> TSWLUT3dlLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWLUT3dlResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ input: String) throws -> TSWLUT3dlResult
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

