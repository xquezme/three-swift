---
title: "BufferGeometrySnapshot"
sidebar_label: "BufferGeometrySnapshot"
description: "An immutable snapshot of geometry data for work outside the owning task."
---

```swift title="Declaration"
public struct BufferGeometrySnapshot: Sendable, Equatable
```

An immutable snapshot of geometry data for work outside the owning task.

The snapshot owns private copies of every attribute. Mutating the source geometry does
not change the snapshot, and the snapshot can cross isolation boundaries. The snapshot
does not copy `userData`.

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The geometry identifier at snapshot time.

### name

```swift title="Declaration"
public let name: String
```

The geometry name at snapshot time.

### type

```swift title="Declaration"
public let type: GeometryType
```

The geometry type at snapshot time.

### attributes

```swift title="Declaration"
public let attributes: [GeometryAttributeName: BufferAttributeSnapshot]
```

Immutable copies of the geometry attributes.

### index

```swift title="Declaration"
public let index: BufferAttributeSnapshot?
```

An immutable copy of the index attribute, when present.

### morphAttributes

```swift title="Declaration"
public let morphAttributes: [GeometryAttributeName: [BufferAttributeSnapshot]]
```

Immutable copies of the morph target attributes.

### boundingBox

```swift title="Declaration"
public let boundingBox: Box3?
```

The cached bounding box at snapshot time, when present.

### boundingSphere

```swift title="Declaration"
public let boundingSphere: Sphere?
```

The cached bounding sphere at snapshot time, when present.

### groups

```swift title="Declaration"
public let groups: [GeometryGroup]
```

The draw groups at snapshot time.

### drawRange

```swift title="Declaration"
public let drawRange: DrawRange
```

The active draw range at snapshot time.

### morphTargetsRelative

```swift title="Declaration"
public let morphTargetsRelative: Bool
```

Whether morph targets are treated as relative offsets.

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/Core/BufferGeometrySnapshot.swift` and module `ThreeGeometries`.

