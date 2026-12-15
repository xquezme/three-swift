---
title: "MeshletCluster"
sidebar_label: "MeshletCluster"
description: "One meshlet cluster with bounds and backface cone data."
---

```swift title="Declaration"
public struct MeshletCluster: Sendable, Equatable
```

One meshlet cluster with bounds and backface cone data.

## Properties

### triangleStart

```swift title="Declaration"
public var triangleStart: Int
```

The first triangle of the cluster in its level triangle list.

### triangleCount

```swift title="Declaration"
public var triangleCount: Int
```

The number of triangles in the cluster.

### vertexIndices

```swift title="Declaration"
public var vertexIndices: [UInt32]
```

The unique vertices used by the cluster.

### center

```swift title="Declaration"
public var center: Vector3
```

The center of the cluster bounding sphere.

### radius

```swift title="Declaration"
public var radius: Float
```

The radius of the cluster bounding sphere.

### coneAxis

```swift title="Declaration"
public var coneAxis: Vector3
```

The unit axis of the normal cone.

### coneCutoff

```swift title="Declaration"
public var coneCutoff: Float
```

The backface culling cutoff. A value of one disables culling.

### backfaceRatio

```swift title="Declaration"
public var backfaceRatio: Float
```

The fraction of cluster triangles that face along the cone axis.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

