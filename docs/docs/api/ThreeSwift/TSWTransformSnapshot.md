---
title: "TSWTransformSnapshot"
sidebar_label: "TSWTransformSnapshot"
description: "Public class TSWTransformSnapshot in ThreeSwift."
---

```swift title="Declaration"
public final class TSWTransformSnapshot: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(object: TSWObject3D)
```

## Properties

### id

```swift title="Declaration"
@objc public var id: Int
```

### name

```swift title="Declaration"
@objc public var name: String
```

### type

```swift title="Declaration"
@objc public var type: TSWObject3DType
```

### parentID

```swift title="Declaration"
@objc public var parentID: Int
```

### hasParentID

```swift title="Declaration"
@objc public var hasParentID: Bool
```

### childrenIDs

```swift title="Declaration"
@objc public var childrenIDs: [Int]
```

### position

```swift title="Declaration"
@objc public var position: TSWVector3
```

### rotation

```swift title="Declaration"
@objc public var rotation: TSWEuler
```

### quaternion

```swift title="Declaration"
@objc public var quaternion: TSWQuaternion
```

### scale

```swift title="Declaration"
@objc public var scale: TSWVector3
```

### matrix

```swift title="Declaration"
@objc public var matrix: TSWMatrix4
```

### matrixWorld

```swift title="Declaration"
@objc public var matrixWorld: TSWMatrix4
```

### modelViewMatrix

```swift title="Declaration"
@objc public var modelViewMatrix: TSWMatrix4
```

### normalMatrix

```swift title="Declaration"
@objc public var normalMatrix: TSWMatrix3
```

### matrixAutoUpdate

```swift title="Declaration"
@objc public var matrixAutoUpdate: Bool
```

### matrixWorldAutoUpdate

```swift title="Declaration"
@objc public var matrixWorldAutoUpdate: Bool
```

### matrixWorldNeedsUpdate

```swift title="Declaration"
@objc public var matrixWorldNeedsUpdate: Bool
```

### visible

```swift title="Declaration"
@objc public var visible: Bool
```

### castShadow

```swift title="Declaration"
@objc public var castShadow: Bool
```

### receiveShadow

```swift title="Declaration"
@objc public var receiveShadow: Bool
```

### frustumCulled

```swift title="Declaration"
@objc public var frustumCulled: Bool
```

### renderOrder

```swift title="Declaration"
@objc public var renderOrder: Int
```

### layers

```swift title="Declaration"
@objc public var layers: TSWLayers
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWSnapshotFacades.swift` and module `ThreeSwift`.

