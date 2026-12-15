---
title: "Rect2"
sidebar_label: "Rect2"
description: "A rectangle in Float32 coordinates with an origin at the top-left corner."
---

```swift title="Declaration"
public struct Rect2: Sendable, Equatable, Hashable
```

A rectangle in Float32 coordinates with an origin at the top-left corner.

```js
// Three.js uses plain objects or vector values for rectangle geometry.
```

```swift
let rect = Rect2(x: 0, y: 0, width: 320, height: 240)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty rectangle at the origin.

### init (2)

```swift title="Declaration"
public init(x: Float, y: Float, width: Float, height: Float)
```

Creates a rectangle with the given origin and size.

### init (3)

```swift title="Declaration"
public init(left: Float, top: Float, width: Float, height: Float)
```

Creates a rectangle with the given left, top, width, and height values.

## Properties

### x

```swift title="Declaration"
public var x: Float
```

The horizontal coordinate of the left edge.

### y

```swift title="Declaration"
public var y: Float
```

The vertical coordinate of the top edge.

### width

```swift title="Declaration"
public var width: Float
```

The width of the rectangle.

### height

```swift title="Declaration"
public var height: Float
```

The height of the rectangle.

### left

```swift title="Declaration"
public var left: Float
```

The horizontal coordinate of the left edge.

### top

```swift title="Declaration"
public var top: Float
```

The vertical coordinate of the top edge.

### right

```swift title="Declaration"
public var right: Float
```

The horizontal coordinate of the right edge.

### bottom

```swift title="Declaration"
public var bottom: Float
```

The vertical coordinate of the bottom edge.

### minX

```swift title="Declaration"
public var minX: Float
```

The smallest horizontal coordinate.

### minY

```swift title="Declaration"
public var minY: Float
```

The smallest vertical coordinate.

### maxX

```swift title="Declaration"
public var maxX: Float
```

The largest horizontal coordinate.

### maxY

```swift title="Declaration"
public var maxY: Float
```

The largest vertical coordinate.

Defined in `Packages/ThreeFoundation/Sources/ThreeMath/Math/Rect2.swift` and module `ThreeMath`.

