---
title: "VXGIConeSample"
sidebar_label: "VXGIConeSample"
description: "The gathered radiance, accumulated occlusion, and distance-weighted AO of a cone."
---

```swift title="Declaration"
public struct VXGIConeSample: Sendable
```

The gathered radiance, accumulated occlusion, and distance-weighted AO of a cone.

## Properties

### color

```swift title="Declaration"
public var color: Vector3
```

### alpha

```swift title="Declaration"
public var alpha: Float
```

The accumulated occlusion.

### ao

```swift title="Declaration"
public var ao: Float
```

The distance-weighted ambient occlusion.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

