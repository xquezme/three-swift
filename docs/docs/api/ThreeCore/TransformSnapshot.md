---
title: "TransformSnapshot"
sidebar_label: "TransformSnapshot"
description: "An immutable snapshot of an object's transform and render state."
---

```swift title="Declaration"
public struct TransformSnapshot: Sendable, Equatable
```

An immutable snapshot of an object's transform and render state.

The snapshot contains value copies of every transform field. It can cross isolation
boundaries for culling, sorting, and transform work without accessing the source object.

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The object identifier at snapshot time.

### name

```swift title="Declaration"
public let name: String
```

The object name at snapshot time.

### type

```swift title="Declaration"
public let type: Object3DType
```

The object type at snapshot time.

### parentID

```swift title="Declaration"
public let parentID: Int?
```

The parent object identifier, when the object has a parent.

### childrenIDs

```swift title="Declaration"
public let childrenIDs: [Int]
```

The child object identifiers at snapshot time.

### up

```swift title="Declaration"
public let up: Vector3
```

The up direction used by `lookAt`.

### position

```swift title="Declaration"
public let position: Vector3
```

The local position.

### rotation

```swift title="Declaration"
public let rotation: Euler
```

The local Euler rotation.

### quaternion

```swift title="Declaration"
public let quaternion: Quaternion
```

The local rotation as a quaternion.

### scale

```swift title="Declaration"
public let scale: Vector3
```

The local scale.

### matrix

```swift title="Declaration"
public let matrix: Matrix4
```

The local transformation matrix.

### matrixWorld

```swift title="Declaration"
public let matrixWorld: Matrix4
```

The world transformation matrix.

### modelViewMatrix

```swift title="Declaration"
public let modelViewMatrix: Matrix4
```

The model-view matrix.

### normalMatrix

```swift title="Declaration"
public let normalMatrix: Matrix3
```

The normal matrix.

### matrixAutoUpdate

```swift title="Declaration"
public let matrixAutoUpdate: Bool
```

Whether the engine recomputes the local matrix each frame.

### matrixWorldAutoUpdate

```swift title="Declaration"
public let matrixWorldAutoUpdate: Bool
```

Whether the engine recomputes the world matrix each frame.

### matrixWorldNeedsUpdate

```swift title="Declaration"
public let matrixWorldNeedsUpdate: Bool
```

Whether the world matrix needs recomputing.

### visible

```swift title="Declaration"
public let visible: Bool
```

Whether the object is rendered.

### castShadow

```swift title="Declaration"
public let castShadow: Bool
```

Whether the object casts shadows.

### receiveShadow

```swift title="Declaration"
public let receiveShadow: Bool
```

Whether the object receives shadows.

### frustumCulled

```swift title="Declaration"
public let frustumCulled: Bool
```

Whether the object participates in frustum culling.

### renderOrder

```swift title="Declaration"
public let renderOrder: Int
```

The rendering order override.

### layers

```swift title="Declaration"
public let layers: Layers
```

The layer membership.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/TransformSnapshot.swift` and module `ThreeCore`.

