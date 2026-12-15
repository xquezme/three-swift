---
title: "TSWNodeCache"
sidebar_label: "TSWNodeCache"
description: "Public class TSWNodeCache in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeCache: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public init(parent: TSWNodeCache)
```

## Properties

### id

```swift title="Declaration"
@objc public var id: Int
```

### parent

```swift title="Declaration"
@objc public var parent: TSWNodeCache?
```

## Methods

### getData

```swift title="Declaration"
@objc public func getData(_ node: TSWNode) -> Any?
```

### setData

```swift title="Declaration"
public func setData(_ data: Any?, for node: TSWNode)
```

### clear

```swift title="Declaration"
@objc public func clear()
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades.swift` and module `ThreeSwift`.

