---
title: "Vector3Node"
sidebar_label: "Vector3Node"
description: "A three-component vector node built from a constant or component nodes."
---

```swift title="Declaration"
public final class Vector3Node: Node
```

A three-component vector node built from a constant or component nodes.

## Initializers

### init

```swift title="Declaration"
public init(_ value: Vector3)
```

Creates a vector node from a value.

### init (2)

```swift title="Declaration"
public init(color: Color)
```

Creates a vector node from a color.

### init (3)

```swift title="Declaration"
public init(_ components: [Node])
```

Creates a vector node from components.

### init (4)

```swift title="Declaration"
public convenience init(_ x: Node, _ y: Node, _ z: Node)
```

Creates a vector node from three scalar nodes.

### init (5)

```swift title="Declaration"
public convenience init()
```

Creates a zero vector node.

### init (6)

```swift title="Declaration"
public convenience init(_ x: Float, _ y: Float, _ z: Float)
```

Creates a vector node from scalar components.

### init (7)

```swift title="Declaration"
public convenience init(_ x: Float, _ y: Float, _ z: Node)
```

Creates a vector node from two scalar components and a node.

### init (8)

```swift title="Declaration"
public convenience init(_ x: Float, _ y: Node, _ z: Float)
```

Creates a vector node from a scalar, a node, and a scalar.

### init (9)

```swift title="Declaration"
public convenience init(_ x: Float, _ y: Node, _ z: Node)
```

Creates a vector node from a scalar and two nodes.

## Properties

### value

```swift title="Declaration"
public let value: Vector3?
```

The constant value, when the node was created from a value.

### components

```swift title="Declaration"
public let components: [Node]
```

The component nodes, when the node was created from nodes.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

