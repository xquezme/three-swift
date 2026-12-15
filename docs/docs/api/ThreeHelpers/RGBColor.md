---
title: "RGBColor"
sidebar_label: "RGBColor"
description: "A linear red, green, and blue color value."
---

```swift title="Declaration"
public struct RGBColor: Sendable, Equatable, Codable
```

A linear red, green, and blue color value.

## Properties

### r

```swift title="Declaration"
public var r: Double = 0
```

The red channel.

### g

```swift title="Declaration"
public var g: Double = 0
```

The green channel.

### b

```swift title="Declaration"
public var b: Double = 0
```

The blue channel.

## Methods

### rgbToHsv

```swift title="Declaration"
public static func rgbToHsv(_ r: Double, _ g: Double, _ b: Double) -> HSVColor
```

Converts RGB values to HSV.

```js
const [ h, s, v ] = rgbToHsv( 1, 0, 0 );
```

```swift
let hsv = RGBColor.rgbToHsv(1, 0, 0)
```

### toHSV

```swift title="Declaration"
public func toHSV() -> HSVColor
```

Converts an RGB color value to HSV.

### applyColorTransform

```swift title="Declaration"
public func applyColorTransform(_ params: ColorGradingParams, pipelineOrder: [String]? = nil) -> RGBColor
```

Applies the parameter pipeline to an RGB color value.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

