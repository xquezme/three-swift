---
title: "CameraUtils"
sidebar_label: "CameraUtils"
description: "Perspective camera framing helpers."
---

```swift title="Declaration"
public enum CameraUtils: Sendable
```

Perspective camera framing helpers.

```js
CameraUtils.frameCorners( camera, bottomLeft, bottomRight, topLeft );
```

```swift
CameraUtils.frameCorners(camera, bottomLeftCorner: bottomLeft, bottomRightCorner: bottomRight, topLeftCorner: topLeft)
```

## Methods

### frameCorners

```swift title="Declaration"
public static func frameCorners(
    _ camera: PerspectiveCamera,
    bottomLeftCorner pa: Vector3,
    bottomRightCorner pb: Vector3,
    topLeftCorner pc: Vector3,
    estimateViewFrustum: Bool = false,
)
```

Sets the camera rotation and projection matrix to frame the given rectangle.
This function ignores the camera FOV. Do not call `updateProjectionMatrix()` after it.

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/Cameras/CameraUtils.swift` and module `ThreeObjects`.

