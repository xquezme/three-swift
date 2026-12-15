---
title: "VXGISceneCollectionOptions"
sidebar_label: "VXGISceneCollectionOptions"
description: "Options for collectSceneTriangles."
---

```swift title="Declaration"
public struct VXGISceneCollectionOptions: Sendable
```

Options for `collectSceneTriangles`.

```js
const result = collectSceneTriangles( scene, {
  bounds, layers, exclude, subVoxelSize: 0.5, maxEdge: 16, minOpacity: 0.1
} );
```

```swift
let result = (scene).collectSceneTriangles(options: VXGISceneCollectionOptions(
    bounds: bounds,
    layers: Layers(),
    exclude: [],
    subVoxelSize: 0.5,
    maxEdge: 16,
    minOpacity: 0.1
))
```

## Properties

### bounds

```swift title="Declaration"
public var bounds: Box3 = Box3()
```

Triangles outside these bounds are skipped.

### layers

```swift title="Declaration"
public var layers: Layers
```

### subVoxelSize

```swift title="Declaration"
public var subVoxelSize: Float
```

Size of a sub-voxel in world units.

### maxEdge

```swift title="Declaration"
public var maxEdge: Float
```

Maximum triangle edge length in sub-voxels before subdivision.

### minOpacity

```swift title="Declaration"
public var minOpacity: Float
```

Triangles with a lower opacity are skipped.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

