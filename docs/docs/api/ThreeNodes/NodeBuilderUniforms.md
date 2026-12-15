---
title: "NodeBuilderUniforms"
sidebar_label: "NodeBuilderUniforms"
description: "Stage-separated uniforms collected by a node builder."
---

```swift title="Declaration"
public struct NodeBuilderUniforms
```

Stage-separated uniforms collected by a node builder.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty uniform collection.

## Properties

### vertex

```swift title="Declaration"
public var vertex: [NodeBuilderUniform] = []
```

Vertex-stage uniforms.

### fragment

```swift title="Declaration"
public var fragment: [NodeBuilderUniform] = []
```

Fragment-stage uniforms.

### all

```swift title="Declaration"
public var all: [NodeBuilderUniform]
```

Returns all entries in vertex then fragment order.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(stage: NodeShaderStage) -> [NodeBuilderUniform]
```

Returns the uniforms for the given stage.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

