---
title: "FrustumVolume"
sidebar_label: "FrustumVolume"
description: "A visibility volume that tests scene objects and sprites."
---

```swift title="Declaration"
public protocol FrustumVolume
```

A visibility volume that tests scene objects and sprites.

`Frustum` and `FrustumArray` conform to this protocol. `Object3D` accepts any
conforming volume in `intersectsFrustum(_:)`.

## Methods

### intersectsObject

```swift title="Declaration"
func intersectsObject(_ object: any Object3DBoundsSource) -> Bool
```

Returns `true` if the object intersects the volume.

### intersectsSprite

```swift title="Declaration"
func intersectsSprite(_ sprite: any SpriteFrustumSource) -> Bool
```

Returns `true` if the sprite intersects the volume.

Defined in `Packages/ThreeFoundation/Sources/ThreeMath/Camera/FrustumVolume.swift` and module `ThreeMath`.

