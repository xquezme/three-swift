---
title: "CameraView"
sidebar_label: "CameraView"
description: "A frustum window specification for a camera view offset."
---

```swift title="Declaration"
public struct CameraView: Sendable, Equatable, Hashable
```

A frustum window specification for a camera view offset.

```js
const view = { enabled: true, fullWidth: 1920, fullHeight: 1080, offsetX: 0, offsetY: 0, width: 1920, height: 1080 };
```

```swift
let view = CameraView(enabled: true, fullWidth: 1920, fullHeight: 1080, offsetX: 0, offsetY: 0, width: 1920, height: 1080)
```

## Properties

### enabled

```swift title="Declaration"
public var enabled: Bool
```

Whether the view offset is applied.

### fullWidth

```swift title="Declaration"
public var fullWidth: Float
```

The full width of the multiview setup.

### fullHeight

```swift title="Declaration"
public var fullHeight: Float
```

The full height of the multiview setup.

### offsetX

```swift title="Declaration"
public var offsetX: Float
```

The horizontal offset of the sub-camera.

### offsetY

```swift title="Declaration"
public var offsetY: Float
```

The vertical offset of the sub-camera.

### width

```swift title="Declaration"
public var width: Float
```

The width of the sub-camera.

### height

```swift title="Declaration"
public var height: Float
```

The height of the sub-camera.

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/Cameras/Camera.swift` and module `ThreeObjects`.

