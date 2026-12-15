---
title: "TSWCache"
sidebar_label: "TSWCache"
description: "Public class TSWCache in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCache: NSObject
```

## Properties

### enabled

```swift title="Declaration"
@objc public static var enabled: Bool
```

### fileCount

```swift title="Declaration"
@objc public static var fileCount: Int
```

### keys

```swift title="Declaration"
@objc public static var keys: [String]
```

## Methods

### add

```swift title="Declaration"
@objc(addKey:file:) public static func add(_ key: String, file: Any)
```

### get

```swift title="Declaration"
@objc(get:) public static func get(_ key: String) -> Any?
```

### remove

```swift title="Declaration"
@objc(remove:) public static func remove(_ key: String)
```

### clear

```swift title="Declaration"
@objc public static func clear()
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/ObjC/TSWInterpolantsAndCore.swift` and module `ThreeSwift`.

