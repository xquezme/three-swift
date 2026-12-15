---
title: "VXGIConeTracer"
sidebar_label: "VXGIConeTracer"
description: "Traces a cone through a voxel volume."
---

```swift title="Declaration"
public struct VXGIConeTracer
```

Traces a cone through a voxel volume.

```js
const trace = createConeTracer( volume, { radianceNode: volume.radianceNode } );
const cone = trace( origin, direction, tanHalfAngle, maxDistance );
```

```swift
let trace = (volume).createConeTracer(options: VXGIConeTracerOptions(radianceNode: volume.radianceNode))
let cone = trace(origin, direction, tanHalfAngle, maxDistance)
```

## Properties

### volume

```swift title="Declaration"
public let volume: VXGIVolume
```

The volume.

### maxSteps

```swift title="Declaration"
public let maxSteps: Int
```

Maximum number of steps per cone.

## Methods

### callAsFunction

```swift title="Declaration"
public func callAsFunction(
    _ origin: Vector3,
    _ direction: Vector3,
    _ tanHalfAngle: Float,
    _ maxDistance: Float,
    _ aoDistance: Float? = nil,
) -> VXGIConeSample
```

Traces a cone and returns the gathered radiance, occlusion, and AO.

### callAsFunction (2)

```swift title="Declaration"
public func callAsFunction(
    origin: Vector3,
    direction: Vector3,
    tanHalfAngle: Float,
    maxDistance: Float,
    aoDistance: Float? = nil,
) -> VXGIConeSample
```

Traces a cone and returns the gathered radiance, occlusion, and AO.

### gather

```swift title="Declaration"
public func gather(
    _ origin: Vector3,
    _ normal: Vector3,
    _ coneCount: Int,
    _ tanHalfAngle: Float,
    _ maxDistance: Float,
    _ rotation: Float,
    _ elevation: Float,
    _ aoDistance: Float? = nil,
) -> VXGIGatherResult
```

Traces stratified cosine-weighted cones around a normal and averages them.

```js
const { color, ao } = gather( trace, origin, normal, 8, tanHalfAngle, maxDistance, rotation, elevation );
```

```swift
let result = (trace).gather(origin, normal, 8, tanHalfAngle, maxDistance, rotation, elevation)
```

### gather (2)

```swift title="Declaration"
public func gather(
    origin: Vector3,
    normal: Vector3,
    coneCount: Int,
    tanHalfAngle: Float,
    maxDistance: Float,
    rotation: Float,
    elevation: Float,
    aoDistance: Float? = nil,
) -> VXGIGatherResult
```

Traces stratified cosine-weighted cones around a normal and averages them.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

