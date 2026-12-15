---
title: "MetalResource"
sidebar_label: "MetalResource"
description: "A Swift wrapper around a Metal resource."
---

```swift title="Declaration"
public protocol MetalResource
```

A Swift wrapper around a Metal resource.

Conforming types expose the underlying allocation for residency, heap inspection, and
purgeable-state control.

```swift
let buffer = argumentBuffer.metalResource
_ = argumentBuffer.setPurgeableState(.volatile)
```

## Properties

### metalResource

```swift title="Declaration"
var metalResource: any MTLResource
```

The underlying Metal resource.

### allocatedSize

```swift title="Declaration"
public var allocatedSize: Int
```

The allocated size of the resource in bytes.

### storageMode

```swift title="Declaration"
public var storageMode: MTLStorageMode
```

The storage mode of the resource.

### cpuCacheMode

```swift title="Declaration"
public var cpuCacheMode: MTLCPUCacheMode
```

The CPU cache mode of the resource.

### hazardTrackingMode

```swift title="Declaration"
public var hazardTrackingMode: MTLHazardTrackingMode
```

The hazard tracking mode of the resource.

### heap

```swift title="Declaration"
public var heap: (any MTLHeap)?
```

The heap that owns this resource, if any.

## Methods

### setPurgeableState

```swift title="Declaration"
public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState
```

Sets the purgeable state and returns the previous state.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalResource.swift` and module `ThreeRenderMetal`.

