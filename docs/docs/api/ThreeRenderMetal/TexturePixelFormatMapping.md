---
title: "TexturePixelFormatMapping"
sidebar_label: "TexturePixelFormatMapping"
description: "Converts a Three.js texture data type and color space into a Metal pixel format."
---

```swift title="Declaration"
public protocol TexturePixelFormatMapping: Sendable
```

Converts a Three.js texture data type and color space into a Metal pixel format.

## Methods

### pixelFormat

```swift title="Declaration"
func pixelFormat(for type: TextureDataType, colorSpace: ColorSpace) -> MTLPixelFormat?
```

Returns the Metal pixel format for a texture type and color space.

### pixelFormat (2)

```swift title="Declaration"
public func pixelFormat(for type: TextureDataType) -> MTLPixelFormat?
```

Returns the Metal pixel format for a texture type in a non-color space.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalPixelFormatMapper.swift` and module `ThreeRenderMetal`.

