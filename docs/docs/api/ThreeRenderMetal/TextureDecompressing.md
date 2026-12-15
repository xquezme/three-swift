---
title: "TextureDecompressing"
sidebar_label: "TextureDecompressing"
description: "Converts a compressed or GPU-only texture into a readable texture."
---

```swift title="Declaration"
public protocol TextureDecompressing: Sendable
```

Converts a compressed or GPU-only texture into a readable texture.

## Methods

### decompress

```swift title="Declaration"
func decompress(
    _ texture: Texture,
    maxTextureSize: Int,
    renderer: MetalRenderer?,
) throws -> Texture
```

Renders a source texture into an offscreen Metal target and returns readable pixels.

### decompress (2)

```swift title="Declaration"
public func decompress(_ texture: Texture, maxTextureSize: Int = .max) throws -> Texture
```

Renders a source texture with the default size limit and a temporary renderer.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/TextureUtilsBlit.swift` and module `ThreeRenderMetal`.

