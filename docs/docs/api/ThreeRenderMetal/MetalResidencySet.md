---
title: "MetalResidencySet"
sidebar_label: "MetalResidencySet"
description: "A Metal residency set that groups allocations for frame-scoped residency."
---

```swift title="Declaration"
public final class MetalResidencySet
```

A Metal residency set that groups allocations for frame-scoped residency.

Residency sets reduce page-fault stalls and driver overhead when a frame touches many
long-lived buffers, textures, or heaps.

```swift
let residency = try renderer.makeResidencySet(label: "SceneResources")
residency.add(texture)
residency.commit()
renderer.attachResidencySet(residency)
```

## Initializers

### init

```swift title="Declaration"
public init(
    device: (any MTLDevice)? = nil,
    label: String? = nil,
    initialCapacity: Int = 0,
) throws
```

Creates a residency set on a Metal device.

- Parameters:
  - device: The Metal device. Defaults to the system default device.
  - label: An optional diagnostic label.
  - initialCapacity: The expected allocation count used to size internal storage.
- Throws: `MetalRenderError.bufferCreation` when the set cannot be created.

## Properties

### device

```swift title="Declaration"
public let device: any MTLDevice
```

The device that owns the residency set.

### value

```swift title="Declaration"
public let value: any MTLResidencySet
```

The underlying Metal residency set.

### label

```swift title="Declaration"
public let label: String?
```

The diagnostic label of the residency set.

### allocatedSize

```swift title="Declaration"
public var allocatedSize: Int
```

The memory footprint of the set at the last commit in bytes.

### allocationCount

```swift title="Declaration"
public var allocationCount: Int
```

The number of allocations in the set, including uncommitted changes.

## Methods

### add

```swift title="Declaration"
public func add(_ allocation: any MTLAllocation)
```

Adds an allocation to the set. Call `commit()` to apply the change.

### add (2)

```swift title="Declaration"
public func add(_ buffer: any MTLBuffer)
```

Adds a buffer to the set. Call `commit()` to apply the change.

### add (3)

```swift title="Declaration"
public func add<Resource: MetalResource>(_ resource: Resource)
```

Adds a wrapped Metal resource to the set. Call `commit()` to apply the change.

### add (4)

```swift title="Declaration"
public func add<Resources: Sequence>(contentsOf resources: Resources) where Resources.Element: MetalResource
```

Adds wrapped Metal resources to the set. Call `commit()` to apply the change.

### add (5)

```swift title="Declaration"
public func add(_ texture: any MTLTexture)
```

Adds a texture to the set. Call `commit()` to apply the change.

### add (6)

```swift title="Declaration"
public func add(_ heap: any MTLHeap)
```

Adds a heap to the set. Call `commit()` to apply the change.

### remove

```swift title="Declaration"
public func remove(_ allocation: any MTLAllocation)
```

Removes an allocation from the set. Call `commit()` to apply the change.

### removeAll

```swift title="Declaration"
public func removeAll()
```

Removes all allocations from the set. Call `commit()` to apply the change.

### contains

```swift title="Declaration"
public func contains(_ allocation: any MTLAllocation) -> Bool
```

Returns whether the set contains an allocation, including uncommitted changes.

### commit

```swift title="Declaration"
public func commit()
```

Applies pending allocation changes to the set.

### requestResidency

```swift title="Declaration"
public func requestResidency()
```

Requests that the set and its committed allocations become resident.

### endResidency

```swift title="Declaration"
public func endResidency()
```

Requests that the set and its committed allocations become non-resident.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Resources/MetalResidencySet.swift` and module `ThreeRenderMetal`.

