---
title: "TSWNodesHandler"
sidebar_label: "TSWNodesHandler"
description: "Public class TSWNodesHandler in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodesHandler: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### nodeFrame

```swift title="Declaration"
@objc public var nodeFrame: TSWNodeFrame
```

### renderer

```swift title="Declaration"
@objc public var renderer: TSWNodeRenderer?
```

### sceneContextCount

```swift title="Declaration"
@objc public var sceneContextCount: Int
```

### programCacheMaterialCount

```swift title="Declaration"
@objc public var programCacheMaterialCount: Int
```

### renderStack

```swift title="Declaration"
@objc public var renderStack: [TSWNodeRenderFrame]
```

## Methods

### setRenderer

```swift title="Declaration"
@objc(setRenderer:) public func setRenderer(_ renderer: TSWNodeRenderer?)
```

### hasCompatibility

```swift title="Declaration"
@objc(hasCompatibility:) public func hasCompatibility(_ name: String) -> Bool
```

### getCacheKey

```swift title="Declaration"
@objc public func getCacheKey() -> String
```

### setCacheKey

```swift title="Declaration"
@objc(setCacheKey:) public func setCacheKey(_ cacheKey: String?)
```

### customProgramCacheKey

```swift title="Declaration"
@objc public func customProgramCacheKey() -> String
```

### customProgramCacheKey (2)

```swift title="Declaration"
public func customProgramCacheKey(for material: TSWNodeMaterial) -> String
```

### customProgramCacheKey (3)

```swift title="Declaration"
public func customProgramCacheKey(for material: TSWMaterial) -> String
```

### getObjectHash

```swift title="Declaration"
@objc(getObjectHash:) public func getObjectHash(_ object: TSWObject3D?) -> String
```

### getOutputCallback

```swift title="Declaration"
@objc(getOutputCallback:) public func getOutputCallback(_ outputNode: TSWNode) -> TSWNode
```

### onDisposeMaterialCallback

```swift title="Declaration"
@objc(onDisposeMaterialCallback:) public func onDisposeMaterialCallback(_ material: TSWMaterial)
```

### onBeforeRenderCallback

```swift title="Declaration"
public func onBeforeRenderCallback(
    renderer: Any?,
    scene: Any?,
    camera: Any?,
    geometry: Any?,
    object: Any?,
)
```

### renderStart

```swift title="Declaration"
public func renderStart(scene: TSWObject3D, camera: TSWObject3D, targetScene: TSWObject3D?)
```

### renderStart (2)

```swift title="Declaration"
public func renderStart(scene: TSWObject3D, camera: TSWObject3D)
```

### updateLights

```swift title="Declaration"
@objc(updateLights:) public func updateLights(_ lights: [TSWObject3D])
```

### renderEnd

```swift title="Declaration"
@objc public func renderEnd()
```

### setObject

```swift title="Declaration"
public func setObject(_ object: TSWObject3D?, nodeMaterial: TSWNodeMaterial)
```

### setObject (2)

```swift title="Declaration"
public func setObject(_ object: TSWObject3D?, material: TSWMaterial)
```

### build

```swift title="Declaration"
public func build(
    material: TSWNodeMaterial,
    object: TSWObject3D?,
    parameters: TSWNodeShaderParameters,
) -> TSWNodeBuilder
```

### build (2)

```swift title="Declaration"
public func build(
    material: TSWMaterial,
    object: TSWObject3D?,
    parameters: TSWNodeShaderParameters,
) -> TSWNodeBuilder?
```

### updateGeometryAttributes

```swift title="Declaration"
public func updateGeometryAttributes(builder: TSWNodeBuilder, geometry: TSWGeometry?)
```

### updateShaderParameters

```swift title="Declaration"
public func updateShaderParameters(builder: TSWNodeBuilder, parameters: TSWNodeShaderParameters)
```

### collectUniformsGroups

```swift title="Declaration"
public func collectUniformsGroups(builder: TSWNodeBuilder) -> [TSWNodeUniformsGroup]
```

### updateNodes

```swift title="Declaration"
@objc(updateNodes:) public func updateNodes(_ updateNodes: [TSWNode])
```

### onUpdateProgram

```swift title="Declaration"
public func onUpdateProgram(
    material: TSWNodeMaterial,
    program: TSWNodeProgram,
    materialProperties: TSWNodeMaterialProperties,
)
```

### onUpdateProgram (2)

```swift title="Declaration"
public func onUpdateProgram(
    material: TSWNodeMaterial,
    programName: String,
    materialProperties: TSWNodeMaterialProperties,
)
```

### updateRenderFrame

```swift title="Declaration"
@objc public func updateRenderFrame()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### generateUniformsList

```swift title="Declaration"
public func generateUniformsList(
    program: TSWNodeShaderProgram?,
    uniforms: [String: TSWNodeUniform],
) -> [String]
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

