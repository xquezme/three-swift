---
title: "KeyframeValueType"
sidebar_label: "KeyframeValueType"
description: "The value type stored by a keyframe track or a property mixer."
---

```swift title="Declaration"
public enum KeyframeValueType: String, Sendable, Hashable, CaseIterable
```

The value type stored by a keyframe track or a property mixer.

## Enumeration Cases

### unspecified

```swift title="Declaration"
case unspecified = ""
/// A scalar number.
```

No value type is assigned.

### number

```swift title="Declaration"
case number
```

### bool

```swift title="Declaration"
case bool
```

A boolean value.

### string

```swift title="Declaration"
case string
```

A string value.

### color

```swift title="Declaration"
case color
```

A color value.

### vector

```swift title="Declaration"
case vector
```

A numeric vector.

### quaternion

```swift title="Declaration"
case quaternion
```

A quaternion.

Defined in `Packages/ThreeAuthoring/Sources/ThreeAnimation/Core/KeyframeValueType.swift` and module `ThreeAnimation`.

