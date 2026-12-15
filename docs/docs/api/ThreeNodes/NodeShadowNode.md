---
title: "NodeShadowNode"
sidebar_label: "NodeShadowNode"
description: "A native shadow node state managed by the renderer shadow pass."
---

```swift title="Declaration"
public final class NodeShadowNode: Node
```

A native shadow node state managed by the renderer shadow pass.

The renderer renders shadow maps. The node keeps the shadow map and depth texture
references and does not trigger another shadow pass.

## Initializers

### init

```swift title="Declaration"
public init(light: Object3D? = nil)
```

Creates a shadow node.

## Properties

### isShadowNode

```swift title="Declaration"
public var isShadowNode: Bool
```

Whether this node is a shadow node.

### shadowMap

```swift title="Declaration"
public var shadowMap: RenderTarget?
```

The renderer shadow map target.

### depthTexture

```swift title="Declaration"
public var depthTexture: RenderTargetTexture?
```

The shadow map depth texture.

### bias

```swift title="Declaration"
public var bias: Float = 0
```

The shadow bias.

### normalBias

```swift title="Declaration"
public var normalBias: Float = 0
```

The shadow normal bias.

### radius

```swift title="Declaration"
public var radius: Float = 1
```

The shadow filter radius.

### intensity

```swift title="Declaration"
public var intensity: Float = 1
```

The shadow intensity.

### isRendererManaged

```swift title="Declaration"
public private(set) var isRendererManaged = false
```

Whether the renderer shadow pass owns this node.

### light

```swift title="Declaration"
public weak var light: Object3D?
```

The light object associated with this node, when available.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### setupRenderTarget

```swift title="Declaration"
public func setupRenderTarget(
    shadowMap: RenderTarget?,
    depthTexture: RenderTargetTexture?,
) -> (shadowMap: RenderTarget?, depthTexture: RenderTargetTexture?)
```

Stores the renderer shadow resources and returns them.

### setupRenderTarget (2)

```swift title="Declaration"
public func setupRenderTarget(shadow: LightShadow) -> (shadowMap: RenderTarget?, depthTexture: RenderTargetTexture?)
```

Collects the renderer shadow resources from a light shadow.

### makeRendererManaged

```swift title="Declaration"
public func makeRendererManaged()
```

Marks this node as managed by the renderer shadow pass.

### updateBefore

```swift title="Declaration"
override public func updateBefore(_ frame: NodeFrame)
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

