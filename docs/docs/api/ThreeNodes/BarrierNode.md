---
title: "BarrierNode"
sidebar_label: "BarrierNode"
description: "Represents a compute control barrier."
---

```swift title="Declaration"
public final class BarrierNode: Node
```

Represents a compute control barrier.

```js
workgroupBarrier();
```

```swift
_ = builder.build(BarrierNode(.workgroup), "void")
```

## Initializers

### init

```swift title="Declaration"
public init(_ scope: ComputeScope)
```

Creates a barrier node for a scope.

## Properties

### scope

```swift title="Declaration"
public let scope: ComputeScope
```

The barrier scope.

### isBarrierNode

```swift title="Declaration"
public var isBarrierNode: Bool
```

Whether this object is a barrier node.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

