---
title: "CurveType"
sidebar_label: "CurveType"
description: "Built-in curve and path type names."
---

```swift title="Declaration"
public enum CurveType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
CustomStringConvertible
```

Built-in curve and path type names.

Use `custom(_:)` for application-specific subclasses. String literals resolve
to the matching built-in case or to `custom(_:)`.

## Enumeration Cases

### curve

```swift title="Declaration"
case curve
```

### lineCurve

```swift title="Declaration"
case lineCurve
```

### lineCurve3

```swift title="Declaration"
case lineCurve3
```

### quadraticBezierCurve

```swift title="Declaration"
case quadraticBezierCurve
```

### quadraticBezierCurve3

```swift title="Declaration"
case quadraticBezierCurve3
```

### cubicBezierCurve

```swift title="Declaration"
case cubicBezierCurve
```

### cubicBezierCurve3

```swift title="Declaration"
case cubicBezierCurve3
```

### ellipseCurve

```swift title="Declaration"
case ellipseCurve
```

### arcCurve

```swift title="Declaration"
case arcCurve
```

### splineCurve

```swift title="Declaration"
case splineCurve
```

### catmullRomCurve3

```swift title="Declaration"
case catmullRomCurve3
```

### nurbsCurve

```swift title="Declaration"
case nurbsCurve
```

### path

```swift title="Declaration"
case path
```

### shape

```swift title="Declaration"
case shape
```

### curvePath

```swift title="Declaration"
case curvePath
```

### shapePath

```swift title="Declaration"
case shapePath
```

### custom

```swift title="Declaration"
case custom(String)
```

## Initializers

### init

```swift title="Declaration"
public init?(rawValue: String)
```

### init (2)

```swift title="Declaration"
public init(_ rawValue: String)
```

### init (3)

```swift title="Declaration"
public init(stringLiteral value: String)
```

## Properties

### rawValue

```swift title="Declaration"
public var rawValue: String
```

### description

```swift title="Declaration"
public var description: String
```

## Methods

### method

```swift title="Declaration"
public static func < (lhs: CurveType, rhs: CurveType) -> Bool
```

## Type Aliases

### RawValue

```swift title="Declaration"
public typealias RawValue = String
```

Defined in `Packages/ThreeRendering/Sources/ThreeCurves/Core/CurveType.swift` and module `ThreeCurves`.

