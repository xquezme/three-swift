---
title: "TSWWorkgroupInfoNode"
sidebar_label: "TSWWorkgroupInfoNode"
description: "Objective-C facade for WorkgroupInfoNode."
---

```swift title="Declaration"
@objc(TSWWorkgroupInfoNode) public final class TSWWorkgroupInfoNode: NSObject
```

Objective-C facade for WorkgroupInfoNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: WorkgroupInfoNode)
```

### init (2)

```swift title="Declaration"
@objc public init(type: String, count: Int)
```

## Properties

### node

```swift title="Declaration"
public let node: WorkgroupInfoNode
```

### scope

```swift title="Declaration"
@objc public var scope: TSWComputeScope
```

### bufferType

```swift title="Declaration"
@objc public var bufferType: String
```

### bufferCount

```swift title="Declaration"
@objc public var bufferCount: Int
```

### isAtomic

```swift title="Declaration"
@objc public var isAtomic: Bool
```

### isWorkgroupInfoNode

```swift title="Declaration"
@objc public var isWorkgroupInfoNode: Bool
```

## Methods

### toAtomic

```swift title="Declaration"
@objc public func toAtomic() -> TSWWorkgroupInfoNode
```

### setName

```swift title="Declaration"
@objc public func setName(_ name: String) -> TSWWorkgroupInfoNode
```

### setScope

```swift title="Declaration"
@objc public func setScope(_ scope: TSWComputeScope) -> TSWWorkgroupInfoNode
```

### element

```swift title="Declaration"
@objc public func element(index: Int) -> TSWWorkgroupInfoElementNode
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWComputeNodesFacades.swift` and module `ThreeSwift`.

