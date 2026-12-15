---
title: "TSWComputeBuiltinNode"
sidebar_label: "TSWComputeBuiltinNode"
description: "Objective-C facade for ComputeBuiltinNode."
---

```swift title="Declaration"
@objc(TSWComputeBuiltinNode) public final class TSWComputeBuiltinNode: NSObject
```

Objective-C facade for ComputeBuiltinNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: ComputeBuiltinNode)
```

### init (2)

```swift title="Declaration"
@objc public init(builtinName: TSWComputeBuiltinName, nodeType: String)
```

## Properties

### node

```swift title="Declaration"
public let node: ComputeBuiltinNode
```

### builtinName

```swift title="Declaration"
@objc public var builtinName: TSWComputeBuiltinName
```

## Methods

### getBuiltinName

```swift title="Declaration"
@objc public func getBuiltinName() -> TSWComputeBuiltinName
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWComputeNodesFacades.swift` and module `ThreeSwift`.

