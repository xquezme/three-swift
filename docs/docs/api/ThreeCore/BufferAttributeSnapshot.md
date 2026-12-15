---
title: "BufferAttributeSnapshot"
sidebar_label: "BufferAttributeSnapshot"
description: "An immutable snapshot of a buffer attribute for work outside the owning task."
---

```swift title="Declaration"
public struct BufferAttributeSnapshot: Sendable, Equatable
```

An immutable snapshot of a buffer attribute for work outside the owning task.

The snapshot owns a copy of the attribute bytes. Mutating the source attribute does not
change the snapshot, and the snapshot can cross isolation boundaries.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String,
    array: TypedArray,
    itemSize: Int,
    count: Int,
    normalized: Bool,
    isPacked: Bool,
    packingMethod: AttributePackingMethod?,
    bytes: Int?,
    usage: Usage,
    gpuType: TextureDataType,
    version: Int,
)
```

## Properties

### name

```swift title="Declaration"
public let name: String
```

The attribute name.

### array

```swift title="Declaration"
public var array: TypedArray
```

A copy of the attribute data.

### itemSize

```swift title="Declaration"
public let itemSize: Int
```

The number of values associated with each vertex.

### count

```swift title="Declaration"
public let count: Int
```

The number of items stored in the attribute.

### normalized

```swift title="Declaration"
public let normalized: Bool
```

Whether integer data are normalized.

### isPacked

```swift title="Declaration"
public let isPacked: Bool
```

Whether the attribute data use a packed encoding.

### packingMethod

```swift title="Declaration"
public let packingMethod: AttributePackingMethod?
```

The packing method used for the attribute data.

### bytes

```swift title="Declaration"
public let bytes: Int?
```

The byte size of the packed attribute data.

### usage

```swift title="Declaration"
public let usage: Usage
```

The intended usage pattern of the data store.

### gpuType

```swift title="Declaration"
public let gpuType: TextureDataType
```

The bound GPU type for shader integer attributes.

### version

```swift title="Declaration"
public let version: Int
```

The attribute version at snapshot time.

## Methods

### copy

```swift title="Declaration"
public func copy() -> BufferAttributeSnapshot
```

Creates a snapshot with a private copy of the attribute bytes.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Buffers/BufferAttributeSnapshot.swift` and module `ThreeCore`.

