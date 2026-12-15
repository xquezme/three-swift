---
title: "MetalIndirectCommandBuffer"
sidebar_label: "MetalIndirectCommandBuffer"
description: "A CPU-recorded Metal indirect command buffer."
---

```swift title="Declaration"
public final class MetalIndirectCommandBuffer
```

A CPU-recorded Metal indirect command buffer.

Indirect command buffers record render commands once and execute them with one encoder call.
The pipeline must set `supportIndirectCommandBuffers` to `true`.

```swift
let commands = try renderer.makeIndirectCommandBuffer(maximumCommandCount: 64)
commands.renderCommand(at: 0).drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
```

## Properties

### value

```swift title="Declaration"
public let value: any MTLIndirectCommandBuffer
```

The underlying Metal indirect command buffer.

### commandCount

```swift title="Declaration"
public let commandCount: Int
```

The maximum number of commands in the buffer.

### bufferIndex

```swift title="Declaration"
public let bufferIndex: Int
```

The shader buffer index used to bind the indirect command buffer, when applicable.

### metalResource

```swift title="Declaration"
public var metalResource: any MTLResource
```

The backing allocation exposed through `MetalResource`.

## Methods

### reset

```swift title="Declaration"
public func reset()
```

Resets all commands in the buffer.

### reset (2)

```swift title="Declaration"
public func reset(range: Range<Int>)
```

Resets commands in a half-open range.

### renderCommand

```swift title="Declaration"
public func renderCommand(at index: Int) -> MetalIndirectRenderCommand
```

Returns the render command encoder for one command slot.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalIndirectCommandBuffer.swift` and module `ThreeRenderMetal`.

