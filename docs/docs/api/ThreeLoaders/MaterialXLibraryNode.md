---
title: "MaterialXLibraryNode"
sidebar_label: "MaterialXLibraryNode"
description: "A node function registered in the MaterialX node library."
---

```swift title="Declaration"
public struct MaterialXLibraryNode: Sendable
```

A node function registered in the MaterialX node library.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The node category name.

### params

```swift title="Declaration"
public let params: [String]
```

The ordered input names.

### usesNode

```swift title="Declaration"
public let usesNode: Bool
```

Whether the node function receives the MaterialX node as its final argument.

### nodeFunc

```swift title="Declaration"
public let nodeFunc: @Sendable ([Node], MaterialXNode?) -> Node
```

The node function.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

