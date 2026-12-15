---
title: "MetalArgumentBuffer"
sidebar_label: "MetalArgumentBuffer"
description: "A Metal argument buffer that encodes buffers, textures, samplers, and constant data into one"
---

```swift title="Declaration"
public final class MetalArgumentBuffer
```

A Metal argument buffer that encodes buffers, textures, samplers, and constant data into one
GPU buffer.

Argument buffers reduce per-draw binding overhead and let shaders read multiple resources
through a single buffer binding.

```swift
let argumentBuffer = try renderer.makeArgumentBuffer(
    arguments: [descriptor],
    bufferIndex: 0,
)
argumentBuffer.setBuffer(vertexBuffer, offset: 0, index: 0)
```

## Initializers

### init

```swift title="Declaration"
public init(
    encoder: any MTLArgumentEncoder,
    bufferIndex: Int = 0,
    additionalLength: Int = 0,
    storageMode: MTLStorageMode = .shared,
) throws
```

Creates an argument buffer from an existing argument encoder.

- Parameters:
  - encoder: The argument encoder that defines the layout.
  - bufferIndex: The shader buffer index used to bind the argument buffer.
  - additionalLength: Extra bytes reserved after the encoded arguments.
  - storageMode: The storage mode for the backing buffer. Defaults to `.shared`.
- Throws: `MetalRenderError.bufferCreation` when the backing buffer cannot be created.

## Properties

### encoder

```swift title="Declaration"
public let encoder: any MTLArgumentEncoder
```

The Metal argument encoder that defines the argument layout.

### buffer

```swift title="Declaration"
public let buffer: any MTLBuffer
```

The GPU buffer that stores the encoded arguments.

### bufferIndex

```swift title="Declaration"
public let bufferIndex: Int
```

The shader buffer index where the argument buffer is bound.

### metalResource

```swift title="Declaration"
public var metalResource: any MTLResource
```

The backing allocation exposed through `MetalResource`.

### encodedLength

```swift title="Declaration"
public var encodedLength: Int
```

The encoded argument length in bytes.

### alignment

```swift title="Declaration"
public var alignment: Int
```

The required alignment of the encoded arguments in bytes.

## Methods

### setBuffer

```swift title="Declaration"
public func setBuffer(_ buffer: (any MTLBuffer)?, offset: Int = 0, index: Int)
```

Encodes a buffer binding at an argument index.

### setTexture

```swift title="Declaration"
public func setTexture(_ texture: (any MTLTexture)?, index: Int)
```

Encodes a texture binding at an argument index.

### setSamplerState

```swift title="Declaration"
public func setSamplerState(_ sampler: (any MTLSamplerState)?, index: Int)
```

Encodes a sampler state binding at an argument index.

### setRenderPipelineState

```swift title="Declaration"
public func setRenderPipelineState(_ pipelineState: (any MTLRenderPipelineState)?, index: Int)
```

Encodes a render pipeline state binding at an argument index.

### setBytes

```swift title="Declaration"
public func setBytes<T>(of value: inout T, index: Int)
```

Encodes an inline constant value at an argument index.

### setBytes (2)

```swift title="Declaration"
public func setBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int)
```

Encodes raw inline constant bytes at an argument index.

### setArgumentBuffer

```swift title="Declaration"
public func setArgumentBuffer(
    _ argumentBuffer: MetalArgumentBuffer?,
    offset: Int = 0,
    index: Int,
)
```

Encodes a nested argument buffer at an argument index of an argument buffer array.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalArgumentBuffer.swift` and module `ThreeRenderMetal`.

