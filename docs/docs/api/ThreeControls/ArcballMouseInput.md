---
title: "ArcballMouseInput"
sidebar_label: "ArcballMouseInput"
description: "The mouse input source bound to an ArcballControls action."
---

```swift title="Declaration"
public enum ArcballMouseInput: RawRepresentable, Hashable, Sendable
```

The mouse input source bound to an `ArcballControls` action.

## Enumeration Cases

### button

```swift title="Declaration"
case button(Int)
```

A mouse button index, such as `0` for the left button.

### wheel

```swift title="Declaration"
case wheel
```

The mouse wheel.

## Initializers

### init

```swift title="Declaration"
public init?(rawValue: String)
```

Creates a mouse input from a button index string or `"WHEEL"`.

## Properties

### rawValue

```swift title="Declaration"
public var rawValue: String
```

The string representation used in Three.js mouse action dictionaries.

Defined in `Packages/ThreeAuthoring/Sources/ThreeControls/Arcball/ArcballControls.swift` and module `ThreeControls`.

