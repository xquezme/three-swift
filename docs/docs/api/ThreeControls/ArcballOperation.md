---
title: "ArcballOperation"
sidebar_label: "ArcballOperation"
description: "The operation performed by an ArcballControls mouse action."
---

```swift title="Declaration"
public enum ArcballOperation: String, Sendable, CaseIterable
```

The operation performed by an `ArcballControls` mouse action.

## Enumeration Cases

### pan

```swift title="Declaration"
case pan = "PAN"
/// Rotate the camera around the trackball center.
```

Pan the camera.

### rotate

```swift title="Declaration"
case rotate = "ROTATE"
/// Zoom the camera.
```

### zoom

```swift title="Declaration"
case zoom = "ZOOM"
/// Change the camera field of view.
```

### fov

```swift title="Declaration"
case fov = "FOV"
}
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeControls/Arcball/ArcballControls.swift` and module `ThreeControls`.

