---
title: "NodeRenderer"
sidebar_label: "NodeRenderer"
description: "The renderer surface used by NodesHandler."
---

```swift title="Declaration"
public protocol NodeRenderer: NodeViewportFramebufferProvider
```

The renderer surface used by `NodesHandler`.

`MetalRenderer` does not conform to this protocol directly because ThreeNodes is a lower
module in the package graph. `setRenderer(_:)` adapts any renderer object through this
protocol or through reflected renderer state.

```js
const key = renderer.toneMapping + renderer.outputColorSpace;
```

```swift
let key = renderer.toneMappingKey + renderer.outputColorSpaceKey
```

## Properties

### toneMapping

```swift title="Declaration"
var toneMapping: ToneMapping
```

The active tone mapping operator.

### outputColorSpace

```swift title="Declaration"
var outputColorSpace: ColorSpace
```

The active output color space.

### toneMappingExposure

```swift title="Declaration"
var toneMappingExposure: Float
```

The exposure multiplier applied before tone mapping.

### supportsTextureCompare

```swift title="Declaration"
var supportsTextureCompare: Bool
```

Whether depth texture comparison is available.

### shadowMapEnabled

```swift title="Declaration"
var shadowMapEnabled: Bool
```

Whether the renderer runs a shadow map pass.

### cacheKey

```swift title="Declaration"
var cacheKey: String
```

A stable renderer program cache key.

### toneMapping (2)

```swift title="Declaration"
public var toneMapping: ToneMapping
```

### outputColorSpace (2)

```swift title="Declaration"
public var outputColorSpace: ColorSpace
```

### toneMappingExposure (2)

```swift title="Declaration"
public var toneMappingExposure: Float
```

### supportsTextureCompare (2)

```swift title="Declaration"
public var supportsTextureCompare: Bool
```

### shadowMapEnabled (2)

```swift title="Declaration"
public var shadowMapEnabled: Bool
```

### cacheKey (2)

```swift title="Declaration"
public var cacheKey: String
```

## Methods

### beginRender

```swift title="Declaration"
func beginRender(_ scene: Object3D?)
```

Starts a render pass for a scene.

### finishRender

```swift title="Declaration"
func finishRender(_ scene: Object3D?)
```

Ends a render pass for a scene.

### advanceRenderFrame

```swift title="Declaration"
func advanceRenderFrame()
```

Advances the renderer render frame counter.

### beginRender (2)

```swift title="Declaration"
public func beginRender(_ scene: Object3D?)
```

### finishRender (2)

```swift title="Declaration"
public func finishRender(_ scene: Object3D?)
```

### advanceRenderFrame (2)

```swift title="Declaration"
public func advanceRenderFrame()
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

