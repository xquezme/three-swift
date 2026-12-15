---
title: "OffscreenMetalCanvas"
sidebar_label: "OffscreenMetalCanvas"
description: "A headless render canvas backed by a 2D Metal texture."
---

```swift title="Declaration"
public final class OffscreenMetalCanvas: MetalCanvas
```

A headless render canvas backed by a 2D Metal texture.

## Initializers

### init

```swift title="Declaration"
public init(
    device: any MTLDevice,
    width: Int,
    height: Int,
    pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
    storageMode: MTLStorageMode = .private
) throws
```

Creates an offscreen canvas with an RGBA8-compatible render target.

- Parameters:
  - device: The Metal device used to create the texture.
  - width: The render target width in pixels; must be positive.
  - height: The render target height in pixels; must be positive.
  - pixelFormat: The color attachment pixel format. Defaults to `.bgra8Unorm_srgb`.
  - storageMode: The texture storage mode. Defaults to `.private`.

## Properties

### device

```swift title="Declaration"
public let device: any MTLDevice
```

The Metal device that owns the render target texture.

### pixelFormat

```swift title="Declaration"
public let pixelFormat: MTLPixelFormat
```

The color attachment pixel format of the render target.

### storageMode

```swift title="Declaration"
public let storageMode: MTLStorageMode
```

The storage mode of the render target texture.

### texture

```swift title="Declaration"
public private(set) var texture: any MTLTexture
```

The render target texture, recreated when the canvas size changes.

### width

```swift title="Declaration"
public var width: Int
```

The width of the render target in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the render target in pixels.

### drawableSize

```swift title="Declaration"
public var drawableSize: CGSize
```

The drawable size in pixels. Setting a new size recreates the render target texture.

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

Creates a render pass descriptor targeting the offscreen texture.

### readbackRGBA8

```swift title="Declaration"
public func readbackRGBA8(using commandQueue: any MTLCommandQueue) throws -> [UInt8]
```

Reads the render target into tightly packed RGBA8 pixel bytes.

The texture is blitted into a shared buffer with a 256-byte aligned bytes-per-row
stride, then converted from the canvas pixel format to RGBA8 order. Supported formats
are `.bgra8Unorm`, `.bgra8Unorm_srgb`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and
`.rgba16Float`.

Defined in `Sources/ThreeRenderMetal/MetalCanvas.swift` and module `ThreeRenderMetal`.

