---
title: "MetalTextureDecompressor"
sidebar_label: "MetalTextureDecompressor"
description: "Native Metal texture decompression by offscreen rendering and readback."
---

```swift title="Declaration"
public struct MetalTextureDecompressor: TextureDecompressing, Sendable
```

Native Metal texture decompression by offscreen rendering and readback.

```js
import * as WebGPUTextureUtils from 'three/addons/utils/WebGPUTextureUtils.js';
const readable = await WebGPUTextureUtils.decompress( compressedTexture );
```

```swift
let readable = try MetalTextureDecompressor().decompress(compressedTexture)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a texture decompressor.

## Methods

### decompress

```swift title="Declaration"
public func decompress(
    _ texture: Texture,
    maxTextureSize: Int = .max,
    renderer: MetalRenderer? = nil,
) throws -> Texture
```

Renders a source texture into an offscreen Metal target and returns readable pixels.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/TextureUtilsBlit.swift` and module `ThreeRenderMetal`.

