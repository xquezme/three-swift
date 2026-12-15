---
title: "ArcballMouseAction"
sidebar_label: "ArcballMouseAction"
description: "A mouse-button or wheel action used by ArcballControls."
---

```swift title="Declaration"
public struct ArcballMouseAction: Sendable, Equatable
```

A mouse-button or wheel action used by `ArcballControls`.

## Properties

### operation

```swift title="Declaration"
public var operation: ArcballOperation
```

The operation performed by the action.

### mouse

```swift title="Declaration"
public var mouse: ArcballMouseInput
```

The mouse button or wheel input.

### key

```swift title="Declaration"
public var key: ArcballKeyModifier?
```

The keyboard modifier, or `nil`.

Defined in `Packages/ThreeAuthoring/Sources/ThreeControls/Arcball/ArcballControls.swift` and module `ThreeControls`.

