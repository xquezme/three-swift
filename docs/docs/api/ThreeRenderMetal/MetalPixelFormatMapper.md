---
title: "MetalPixelFormatMapper"
sidebar_label: "MetalPixelFormatMapper"
description: "Native Metal pixel format mapping for texture uploads and render targets."
---

```swift title="Declaration"
public struct MetalPixelFormatMapper: TexturePixelFormatMapping, Sendable
```

Native Metal pixel format mapping for texture uploads and render targets.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a pixel format mapper.

## Methods

### pixelFormat

```swift title="Declaration"
public func pixelFormat(
    for type: TextureDataType,
    colorSpace: ColorSpace = NoColorSpace,
) -> MTLPixelFormat?
```

Returns the Metal pixel format for a texture type and color space.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalPixelFormatMapper.swift` and module `ThreeRenderMetal`.

