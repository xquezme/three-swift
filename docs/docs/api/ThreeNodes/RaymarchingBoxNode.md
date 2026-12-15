---
title: "RaymarchingBoxNode"
sidebar_label: "RaymarchingBoxNode"
description: "A node graph that raymarches a unit box volume."
---

```swift title="Declaration"
public final class RaymarchingBoxNode: Node
```

A node graph that raymarches a unit box volume.

```js
RaymarchingBox( steps, ( { positionRay, stepSize } ) => {
    const density = positionRay.length();
} );
```

```swift
let box = RaymarchingBoxNode(steps: 32) { sample, builder in
    let density = sample.positionRay.length()
    _ = builder.build(density.mul(sample.stepSize), "float")
}
```

## Initializers

### init

```swift title="Declaration"
public init(
    steps: Node,
    callback: @escaping (RaymarchingBoxSample, NodeBuilder) -> Void,
)
```

Creates a raymarching box node.

### init (2)

```swift title="Declaration"
public convenience init(
    steps: Int,
    callback: @escaping (RaymarchingBoxSample, NodeBuilder) -> Void,
)
```

Performs raymarching in a unit box with a fixed integer step count.

## Properties

### steps

```swift title="Declaration"
public let steps: Node
```

The step count node.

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

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/RaymarchingBox.swift` and module `ThreeNodes`.

