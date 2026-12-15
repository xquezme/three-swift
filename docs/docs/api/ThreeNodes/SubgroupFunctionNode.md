---
title: "SubgroupFunctionNode"
sidebar_label: "SubgroupFunctionNode"
description: "Represents a subgroup or warp intrinsic."
---

```swift title="Declaration"
public final class SubgroupFunctionNode: Node
```

Represents a subgroup or warp intrinsic.

```js
const sum = subgroupAdd( value );
```

```swift
let sum = subgroupAdd(value)
```

## Initializers

### init

```swift title="Declaration"
public init(_ method: SubgroupMethod, _ aNode: Node? = nil, _ bNode: Node? = nil)
```

Creates a subgroup function node.

## Properties

### method

```swift title="Declaration"
public let method: SubgroupMethod
```

The subgroup method.

### aNode

```swift title="Declaration"
public let aNode: Node?
```

The first argument, when present.

### bNode

```swift title="Declaration"
public let bNode: Node?
```

The second argument, when present.

### subgroupElect

```swift title="Declaration"
public static let subgroupElect = SubgroupMethod.subgroupElect
```

The subgroup elect method name.

### subgroupBallot

```swift title="Declaration"
public static let subgroupBallot = SubgroupMethod.subgroupBallot
```

The subgroup ballot method name.

### subgroupAdd

```swift title="Declaration"
public static let subgroupAdd = SubgroupMethod.subgroupAdd
```

The subgroup add method name.

### subgroupInclusiveAdd

```swift title="Declaration"
public static let subgroupInclusiveAdd = SubgroupMethod.subgroupInclusiveAdd
```

The subgroup inclusive add method name.

### subgroupExclusiveAdd

```swift title="Declaration"
public static let subgroupExclusiveAdd = SubgroupMethod.subgroupExclusiveAdd
```

The subgroup exclusive add method name.

### subgroupMul

```swift title="Declaration"
public static let subgroupMul = SubgroupMethod.subgroupMul
```

The subgroup multiply method name.

### subgroupInclusiveMul

```swift title="Declaration"
public static let subgroupInclusiveMul = SubgroupMethod.subgroupInclusiveMul
```

The subgroup inclusive multiply method name.

### subgroupExclusiveMul

```swift title="Declaration"
public static let subgroupExclusiveMul = SubgroupMethod.subgroupExclusiveMul
```

The subgroup exclusive multiply method name.

### subgroupAnd

```swift title="Declaration"
public static let subgroupAnd = SubgroupMethod.subgroupAnd
```

The subgroup bitwise and method name.

### subgroupOr

```swift title="Declaration"
public static let subgroupOr = SubgroupMethod.subgroupOr
```

The subgroup bitwise or method name.

### subgroupXor

```swift title="Declaration"
public static let subgroupXor = SubgroupMethod.subgroupXor
```

The subgroup bitwise xor method name.

### subgroupMin

```swift title="Declaration"
public static let subgroupMin = SubgroupMethod.subgroupMin
```

The subgroup minimum method name.

### subgroupMax

```swift title="Declaration"
public static let subgroupMax = SubgroupMethod.subgroupMax
```

The subgroup maximum method name.

### subgroupAll

```swift title="Declaration"
public static let subgroupAll = SubgroupMethod.subgroupAll
```

The subgroup all method name.

### subgroupAny

```swift title="Declaration"
public static let subgroupAny = SubgroupMethod.subgroupAny
```

The subgroup any method name.

### subgroupBroadcastFirst

```swift title="Declaration"
public static let subgroupBroadcastFirst = SubgroupMethod.subgroupBroadcastFirst
```

The subgroup broadcast first method name.

### subgroupBroadcast

```swift title="Declaration"
public static let subgroupBroadcast = SubgroupMethod.subgroupBroadcast
```

The subgroup broadcast method name.

### subgroupShuffle

```swift title="Declaration"
public static let subgroupShuffle = SubgroupMethod.subgroupShuffle
```

The subgroup shuffle method name.

### subgroupShuffleXor

```swift title="Declaration"
public static let subgroupShuffleXor = SubgroupMethod.subgroupShuffleXor
```

The subgroup shuffle xor method name.

### subgroupShuffleUp

```swift title="Declaration"
public static let subgroupShuffleUp = SubgroupMethod.subgroupShuffleUp
```

The subgroup shuffle up method name.

### subgroupShuffleDown

```swift title="Declaration"
public static let subgroupShuffleDown = SubgroupMethod.subgroupShuffleDown
```

The subgroup shuffle down method name.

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

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

