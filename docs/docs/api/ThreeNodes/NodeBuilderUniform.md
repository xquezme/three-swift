---
title: "NodeBuilderUniform"
sidebar_label: "NodeBuilderUniform"
description: "A uniform entry produced by a native node build."
---

```swift title="Declaration"
public struct NodeBuilderUniform
```

A uniform entry produced by a native node build.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The uniform field name.

### type

```swift title="Declaration"
public let type: String
```

The node type.

### stage

```swift title="Declaration"
public let stage: NodeShaderStage
```

The shader stage.

### node

```swift title="Declaration"
public let node: NodeUniform?
```

The backing node uniform, or `nil` for a built-in field.

### uniformNode

```swift title="Declaration"
public let uniformNode: UniformNode?
```

The backing uniform node, or `nil` for a built-in field.

### nodeUniform

```swift title="Declaration"
public var nodeUniform: NodeUniform?
```

Three.js-compatible alias for `node`.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

