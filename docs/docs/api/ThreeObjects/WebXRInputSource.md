---
title: "WebXRInputSource"
sidebar_label: "WebXRInputSource"
description: "A typed XR input source consumed by WebXRController."
---

```swift title="Declaration"
public struct WebXRInputSource: Sendable, Equatable, EventPayload
```

A typed XR input source consumed by `WebXRController`.

## Properties

### eventValue

```swift title="Declaration"
public var eventValue: EventValue
```

Returns the event payload representation.

### handedness

```swift title="Declaration"
public var handedness: WebXRHandedness
```

The handedness label.

### hasHand

```swift title="Declaration"
public var hasHand: Bool
```

Whether the source exposes hand joints.

### targetRayPose

```swift title="Declaration"
public var targetRayPose: WebXRPose?
```

The target ray pose.

### gripPose

```swift title="Declaration"
public var gripPose: WebXRPose?
```

The grip pose.

### jointPoses

```swift title="Declaration"
public var jointPoses: [String: WebXRPose]
```

Hand joint poses keyed by joint name.

### isVisibilityBlurred

```swift title="Declaration"
public var isVisibilityBlurred: Bool
```

Whether the session visibility is blurred.

### profile

```swift title="Declaration"
public var profile: String
```

The input profile name reported by the XR input source.

### targetRayMode

```swift title="Declaration"
public var targetRayMode: WebXRTargetRayMode
```

The target ray mode.

### hasGamepad

```swift title="Declaration"
public var hasGamepad: Bool
```

Whether a gamepad is attached to the input source.

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/XR/WebXRController.swift` and module `ThreeObjects`.

