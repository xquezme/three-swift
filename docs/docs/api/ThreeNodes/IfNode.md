---
title: "IfNode"
sidebar_label: "IfNode"
description: "Generates an if/else statement block."
---

```swift title="Declaration"
public final class IfNode: Node
```

Generates an `if`/`else` statement block.

## Initializers

### init

```swift title="Declaration"
public init(
    _ conditionNode: Node,
    _ body: @escaping (NodeBuilder) -> Void,
    else elseBody: ((NodeBuilder) -> Void)? = nil,
)
```

Creates an if node.

## Properties

### conditionNode

```swift title="Declaration"
public let conditionNode: Node
```

The condition node.

## Methods

### elseDo

```swift title="Declaration"
public func elseDo(_ body: @escaping (NodeBuilder) -> Void) -> Self
```

Configures the else block.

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

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

