---
title: "TSWPMREMGenerator"
sidebar_label: "TSWPMREMGenerator"
description: "Public class TSWPMREMGenerator in ThreeSwift."
---

```swift title="Declaration"
public final class TSWPMREMGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: TSWRenderer)
```

## Methods

### fromEquirectangular

```swift title="Declaration"
public func fromEquirectangular(
    _ equirectangular: TSWTexture,
    renderTarget: TSWMetalCubeRenderTarget?,
) throws -> TSWMetalCubeRenderTarget
```

### fromEquirectangular (2)

```swift title="Declaration"
public func fromEquirectangular(_ equirectangular: TSWTexture) throws -> TSWMetalCubeRenderTarget
```

### fromCubemap

```swift title="Declaration"
public func fromCubemap(
    _ cubemap: TSWTexture,
    renderTarget: TSWMetalCubeRenderTarget?,
) throws -> TSWMetalCubeRenderTarget
```

### fromCubemap (2)

```swift title="Declaration"
public func fromCubemap(_ cubemap: TSWTexture) throws -> TSWMetalCubeRenderTarget
```

### fromScene

```swift title="Declaration"
public func fromScene(
    _ scene: TSWScene,
    sigma: Float,
    near: Float,
    far: Float,
    options: TSWPMREMGeneratorFromSceneOptions,
) throws -> TSWMetalCubeRenderTarget
```

### fromScene (2)

```swift title="Declaration"
public func fromScene(_ scene: TSWScene) throws -> TSWMetalCubeRenderTarget
```

### compileEquirectangularShader

```swift title="Declaration"
@objc public func compileEquirectangularShader()
```

### compileCubemapShader

```swift title="Declaration"
@objc public func compileCubemapShader()
```

### lodToRoughness

```swift title="Declaration"
public static func lodToRoughness(lod: Float, maxLod: Float) -> Float
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWRenderFacades.swift` and module `ThreeSwift`.

