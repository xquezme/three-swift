---
title: "MetalIndirectRenderCommand"
sidebar_label: "MetalIndirectRenderCommand"
description: "Records one render command inside an indirect command buffer."
---

```swift title="Declaration"
public struct MetalIndirectRenderCommand
```

Records one render command inside an indirect command buffer.

## Properties

### value

```swift title="Declaration"
public let value: any MTLIndirectRenderCommand
```

The underlying Metal indirect render command.

### index

```swift title="Declaration"
public let index: Int
```

The command slot index.

## Methods

### reset

```swift title="Declaration"
public func reset()
```

Resets this command to an empty state.

### setRenderPipelineState

```swift title="Declaration"
public func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState)
```

Sets the render pipeline state used by this command.

### setVertexBuffer

```swift title="Declaration"
public func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int = 0, index: Int)
```

Sets a vertex buffer at a binding index.

### setFragmentBuffer

```swift title="Declaration"
public func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int = 0, index: Int)
```

Sets a fragment buffer at a binding index.

### drawPrimitives

```swift title="Declaration"
public func drawPrimitives(
    type: MTLPrimitiveType = .triangle,
    vertexStart: Int,
    vertexCount: Int,
    instanceCount: Int = 1,
    baseInstance: Int = 0,
)
```

Records a non-indexed draw.

### drawIndexedPrimitives

```swift title="Declaration"
public func drawIndexedPrimitives(
    type: MTLPrimitiveType = .triangle,
    indexCount: Int,
    indexType: MTLIndexType,
    indexBuffer: any MTLBuffer,
    indexBufferOffset: Int = 0,
    instanceCount: Int = 1,
    baseVertex: Int = 0,
    baseInstance: Int = 0,
)
```

Records an indexed draw.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalIndirectCommandBuffer.swift` and module `ThreeRenderMetal`.

