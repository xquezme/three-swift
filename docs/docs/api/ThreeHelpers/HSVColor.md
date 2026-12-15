---
title: "HSVColor"
sidebar_label: "HSVColor"
description: "A hue, saturation, and value color value."
---

```swift title="Declaration"
public struct HSVColor: Sendable, Equatable, Codable
```

A hue, saturation, and value color value.

## Properties

### h

```swift title="Declaration"
public var h: Double = 0
```

The hue in the range 0 to 1.

### s

```swift title="Declaration"
public var s: Double = 0
```

The saturation in the range 0 to 1.

### v

```swift title="Declaration"
public var v: Double = 0
```

The value in the range 0 to 1.

## Methods

### hsvToRgb

```swift title="Declaration"
public static func hsvToRgb(_ h: Double, _ s: Double, _ v: Double) -> RGBColor
```

Converts HSV values to RGB.

```js
const [ r, g, b ] = hsvToRgb( 0, 1, 1 );
```

```swift
let rgb = HSVColor.hsvToRgb(0, 1, 1)
```

### toRGB

```swift title="Declaration"
public func toRGB() -> RGBColor
```

Converts an HSV color value to RGB.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

