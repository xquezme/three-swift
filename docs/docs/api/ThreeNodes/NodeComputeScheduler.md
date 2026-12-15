---
title: "NodeComputeScheduler"
sidebar_label: "NodeComputeScheduler"
description: "A renderer that can dispatch a compute node during a render frame."
---

```swift title="Declaration"
public protocol NodeComputeScheduler: AnyObject
```

A renderer that can dispatch a compute node during a render frame.

`MetalRenderer` conforms to this protocol so `ComputeNode.updateBefore(_:)` can
dispatch automatically from the node frame.

## Methods

### compute

```swift title="Declaration"
func compute(_ computeNode: ComputeNode) throws
}
```

Compiles and runs a compute node.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

