---
title: "TSWNodeShadowNode"
sidebar_label: "TSWNodeShadowNode"
description: "Public class TSWNodeShadowNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeShadowNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(light: TSWObject3D?)
```

### init (2)

```swift title="Declaration"
@objc public override init()
```

## Properties

### isShadowNode

```swift title="Declaration"
@objc public var isShadowNode: Bool
```

### shadowMap

```swift title="Declaration"
@objc public var shadowMap: TSWRenderTarget?
```

### depthTexture

```swift title="Declaration"
@objc public var depthTexture: TSWRenderTargetTexture?
```

### bias

```swift title="Declaration"
@objc public var bias: Float
```

### normalBias

```swift title="Declaration"
@objc public var normalBias: Float
```

### radius

```swift title="Declaration"
@objc public var radius: Float
```

### intensity

```swift title="Declaration"
@objc public var intensity: Float
```

### isRendererManaged

```swift title="Declaration"
@objc public var isRendererManaged: Bool
```

### light

```swift title="Declaration"
@objc public var light: TSWObject3D?
```

## Methods

### setupRenderTarget

```swift title="Declaration"
public func setupRenderTarget(shadowMap: TSWRenderTarget?, depthTexture: TSWRenderTargetTexture?)
```

### setupRenderTarget (2)

```swift title="Declaration"
public func setupRenderTarget(shadow: TSWLightShadow)
```

### makeRendererManaged

```swift title="Declaration"
@objc public func makeRendererManaged()
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

