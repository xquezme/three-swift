---
title: "AtomicFunctionNode"
sidebar_label: "AtomicFunctionNode"
description: "Represents an atomic operation on a storage or workgroup buffer element."
---

```swift title="Declaration"
public final class AtomicFunctionNode: Node
```

Represents an atomic operation on a storage or workgroup buffer element.

```js
atomicAdd( counter.element( uint( 0 ) ), uint( 1 ) );
```

```swift
_ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
```

## Initializers

### init

```swift title="Declaration"
public init(method: AtomicMethod, pointerNode: Node, valueNode: Node? = nil)
```

Creates an atomic function node.

## Properties

### method

```swift title="Declaration"
public let method: AtomicMethod
```

The atomic operation.

### pointerNode

```swift title="Declaration"
public let pointerNode: Node
```

The pointer node that references the atomic element.

### valueNode

```swift title="Declaration"
public let valueNode: Node?
```

The value node, or `nil` for a load.

### atomicLoad

```swift title="Declaration"
public static let atomicLoad = AtomicMethod.atomicLoad
```

The atomic load operation.

### atomicStore

```swift title="Declaration"
public static let atomicStore = AtomicMethod.atomicStore
```

The atomic store operation.

### atomicAdd

```swift title="Declaration"
public static let atomicAdd = AtomicMethod.atomicAdd
```

The atomic add operation.

### atomicSub

```swift title="Declaration"
public static let atomicSub = AtomicMethod.atomicSub
```

The atomic subtract operation.

### atomicMax

```swift title="Declaration"
public static let atomicMax = AtomicMethod.atomicMax
```

The atomic maximum operation.

### atomicMin

```swift title="Declaration"
public static let atomicMin = AtomicMethod.atomicMin
```

The atomic minimum operation.

### atomicAnd

```swift title="Declaration"
public static let atomicAnd = AtomicMethod.atomicAnd
```

The atomic bitwise and operation.

### atomicOr

```swift title="Declaration"
public static let atomicOr = AtomicMethod.atomicOr
```

The atomic bitwise or operation.

### atomicXor

```swift title="Declaration"
public static let atomicXor = AtomicMethod.atomicXor
```

The atomic bitwise xor operation.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### getInputType

```swift title="Declaration"
public func getInputType(_ builder: NodeBuilder) -> String
```

Returns the pointer element type.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

