---
title: "NodeMaterialOutputNode"
sidebar_label: "NodeMaterialOutputNode"
description: "The material output node that composes fog, output callback, tone mapping, and color space."
---

```swift title="Declaration"
public final class NodeMaterialOutputNode: Node
```

The material output node that composes fog, output callback, tone mapping, and color space.

## Initializers

### init

```swift title="Declaration"
public init(
    material: NodeMaterial,
    originalFragmentNode: Node?,
    fogNode: NodeFogNode?,
    context: NodeBuilderContext,
)
```

Creates a material output node.

## Properties

### material

```swift title="Declaration"
public weak var material: NodeMaterial?
```

The material being built.

### originalFragmentNode

```swift title="Declaration"
public let originalFragmentNode: Node?
```

The fragment node replaced during the build.

### fogNode

```swift title="Declaration"
public let fogNode: NodeFogNode?
```

The scene fog node, when fog is active.

### context

```swift title="Declaration"
public let context: NodeBuilderContext
```

The builder context.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

