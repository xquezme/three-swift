---
title: "TSWRequestPriority"
sidebar_label: "TSWRequestPriority"
description: "Public class TSWRequestPriority in ThreeSwift."
---

```swift title="Declaration"
public final class TSWRequestPriority: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(rawValue: String)
```

## Properties

### rawValue

```swift title="Declaration"
@objc public var rawValue: String
```

### isValid

```swift title="Declaration"
@objc public var isValid: Bool
```

### high

```swift title="Declaration"
@objc public static var high: TSWRequestPriority
```

### low

```swift title="Declaration"
@objc public static var low: TSWRequestPriority
```

### auto

```swift title="Declaration"
@objc public static var auto: TSWRequestPriority
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWRequestPriority) -> Bool
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/ObjC/TSWLoaderOptions.swift` and module `ThreeSwift`.

