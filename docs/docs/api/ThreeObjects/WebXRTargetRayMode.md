---
title: "WebXRTargetRayMode"
sidebar_label: "WebXRTargetRayMode"
description: "The target ray mode of a WebXR input source."
---

```swift title="Declaration"
public enum WebXRTargetRayMode: String, Sendable, Hashable, CaseIterable
```

The target ray mode of a WebXR input source.

## Enumeration Cases

### trackedPointer

```swift title="Declaration"
case trackedPointer = "tracked-pointer"
/// The input source follows the gaze of the viewer.
```

The input source follows a tracked controller.

### gaze

```swift title="Declaration"
case gaze
```

### screen

```swift title="Declaration"
case screen
```

The input source selects on a screen.

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/XR/WebXRTargetRayMode.swift` and module `ThreeObjects`.

