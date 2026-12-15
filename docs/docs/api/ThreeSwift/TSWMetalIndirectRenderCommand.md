---
title: "TSWMetalIndirectRenderCommand"
sidebar_label: "TSWMetalIndirectRenderCommand"
description: "Public class TSWMetalIndirectRenderCommand in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalIndirectRenderCommand: NSObject
```

## Properties

### index

```swift title="Declaration"
@objc public var index: Int
```

## Methods

### reset

```swift title="Declaration"
@objc public func reset()
```

### setRenderPipelineState

```swift title="Declaration"
public func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState)
```

### setVertexBuffer

```swift title="Declaration"
public func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int)
```

### setFragmentBuffer

```swift title="Declaration"
public func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int)
```

### drawPrimitives

```swift title="Declaration"
public func drawPrimitives(
    vertexStart: Int,
    vertexCount: Int,
    instanceCount: Int,
    baseInstance: Int,
)
```

### drawIndexedPrimitives

```swift title="Declaration"
public func drawIndexedPrimitives(
    indexCount: Int,
    indexType: MTLIndexType,
    indexBuffer: any MTLBuffer,
    indexBufferOffset: Int,
    instanceCount: Int,
    baseVertex: Int,
    baseInstance: Int,
)
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWMetalFeatureFacades.swift` and module `ThreeSwift`.

