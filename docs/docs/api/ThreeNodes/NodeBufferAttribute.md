---
title: "NodeBufferAttribute"
sidebar_label: "NodeBufferAttribute"
description: "An attribute added to a geometry by a node build."
---

```swift title="Declaration"
public struct NodeBufferAttribute
```

An attribute added to a geometry by a node build.

## Properties

### name

```swift title="Declaration"
public let name: GeometryAttributeName
```

The geometry attribute name.

### node

```swift title="Declaration"
public let node: Node?
```

The node that owns the attribute.

### attribute

```swift title="Declaration"
public let attribute: (any GeometryAttribute)?
```

The attribute data.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

