---
title: "NodeOutputNode"
sidebar_label: "NodeOutputNode"
description: "A node that applies tone mapping and output color-space conversion in native MSL."
---

```swift title="Declaration"
public final class NodeOutputNode: Node
```

A node that applies tone mapping and output color-space conversion in native MSL.

```js
outputNode = outputNode.toneMapping( toneMapping );
outputNode = workingToColorSpace( outputNode, outputColorSpace );
```

```swift
let output = NodeOutputNode(node: node, toneMapping: .acesFilmic, outputColorSpace: .srgb)
```

## Initializers

### init

```swift title="Declaration"
public init(
    node: Node,
    toneMapping: ToneMapping = .noToneMapping,
    outputColorSpace: ColorSpace = .srgb,
    exposure: Float = 1,
)
```

Creates an output node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The wrapped color node.

### toneMapping

```swift title="Declaration"
public let toneMapping: ToneMapping
```

The tone mapping operator.

### outputColorSpace

```swift title="Declaration"
public let outputColorSpace: ColorSpace
```

The output color space.

### exposure

```swift title="Declaration"
public let exposure: Float
```

The exposure multiplier.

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

### customCacheKey

```swift title="Declaration"
override public func customCacheKey() -> Int
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

