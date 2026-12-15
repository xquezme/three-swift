---
title: "CoordinateSystem"
sidebar_label: "CoordinateSystem"
description: "The coordinate system used by projection matrix builders."
---

```swift title="Declaration"
public enum CoordinateSystem: Int, Sendable, Hashable, CaseIterable
```

The coordinate system used by projection matrix builders.

```js
const m = new THREE.Matrix4().makePerspective( -1, 1, 1, -1, 1, 100, THREE.WebGLCoordinateSystem );
```

```swift
let m = Matrix4().makePerspective(-1, 1, 1, -1, 1, 100, .standard)
```

## Enumeration Cases

### standard

```swift title="Declaration"
case standard = 2000
```

The clip space used by Three.js projection matrices, with depth from -1 to 1.

### metal

```swift title="Declaration"
case metal = 2001
```

The Metal clip space, with depth from 0 to 1.

Defined in `Packages/ThreeFoundation/Sources/ThreeMath/Math/CoordinateSystem.swift` and module `ThreeMath`.

