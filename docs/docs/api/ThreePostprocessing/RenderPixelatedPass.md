---
title: "RenderPixelatedPass"
sidebar_label: "RenderPixelatedPass"
description: "A render pass that produces a pixelated beauty pass."
---

```swift title="Declaration"
public final class RenderPixelatedPass: Pass
```

A render pass that produces a pixelated beauty pass.

```js
const pass = new RenderPixelatedPass( 6, scene, camera );
composer.addPass( pass );
```

```swift
let pass = RenderPixelatedPass(pixelSize: 6, scene: scene, camera: camera)
composer.addPass(pass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    pixelSize: Float,
    scene: Scene,
    camera: Camera,
    normalEdgeStrength: Float = 0.3,
    depthEdgeStrength: Float = 1.0,
)
```

## Properties

### pixelSize

```swift title="Declaration"
public var pixelSize: Float
```

### scene

```swift title="Declaration"
public let scene: Scene
```

### camera

```swift title="Declaration"
public let camera: Camera
```

### renderPass

```swift title="Declaration"
public let renderPass: RenderPass
```

### pixelation

```swift title="Declaration"
public let pixelation: PixelationPass
```

### normalEdgeStrength

```swift title="Declaration"
public var normalEdgeStrength: Float
```

### depthEdgeStrength

```swift title="Declaration"
public var depthEdgeStrength: Float
```

## Methods

### render

```swift title="Declaration"
public override func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: Float,
    maskActive: Bool,
)
```

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/Core/RenderPixelatedPass.swift` and module `ThreePostprocessing`.

