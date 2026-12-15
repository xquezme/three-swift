---
title: "TSWOperatorNode"
sidebar_label: "TSWOperatorNode"
description: "Public class TSWOperatorNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWOperatorNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(op: String, aNode: TSWNode, bNode: TSWNode?, extra: [TSWNode])
```

### init (2)

```swift title="Declaration"
public convenience init(op: String, aNode: TSWNode, bNode: TSWNode?)
```

## Properties

### op

```swift title="Declaration"
@objc public var op: String
```

### operands

```swift title="Declaration"
@objc public var operands: [TSWNode]
```

### isOperatorNode

```swift title="Declaration"
@objc public var isOperatorNode: Bool
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades2.swift` and module `ThreeSwift`.

