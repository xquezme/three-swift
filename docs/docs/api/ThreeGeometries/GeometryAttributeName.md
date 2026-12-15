---
title: "GeometryAttributeName"
sidebar_label: "GeometryAttributeName"
description: "The name of a geometry attribute."
---

```swift title="Declaration"
public enum GeometryAttributeName: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
CustomStringConvertible
```

The name of a geometry attribute.

Built-in Three.js attributes have dedicated cases. Use `custom(_:)` for
application-specific attribute names. String literals resolve to the matching
built-in case or to `custom(_:)`.

## Enumeration Cases

### position

```swift title="Declaration"
case position
```

### normal

```swift title="Declaration"
case normal
```

### tangent

```swift title="Declaration"
case tangent
```

### uv

```swift title="Declaration"
case uv
```

### uv1

```swift title="Declaration"
case uv1
```

### uv2

```swift title="Declaration"
case uv2
```

### uv3

```swift title="Declaration"
case uv3
```

### uv4

```swift title="Declaration"
case uv4
```

### color

```swift title="Declaration"
case color
```

### skinIndex

```swift title="Declaration"
case skinIndex
```

### skinWeight

```swift title="Declaration"
case skinWeight
```

### lineDistance

```swift title="Declaration"
case lineDistance
```

### instanceStart

```swift title="Declaration"
case instanceStart
```

### instanceEnd

```swift title="Declaration"
case instanceEnd
```

### instanceColorStart

```swift title="Declaration"
case instanceColorStart
```

### instanceColorEnd

```swift title="Declaration"
case instanceColorEnd
```

### instanceDistanceStart

```swift title="Declaration"
case instanceDistanceStart
```

### instanceDistanceEnd

```swift title="Declaration"
case instanceDistanceEnd
```

### instanceUVW

```swift title="Declaration"
case instanceUVW
```

### partId

```swift title="Declaration"
case partId
```

### covariance

```swift title="Declaration"
case covariance
```

### sphericalHarmonics1

```swift title="Declaration"
case sphericalHarmonics1
```

### sphericalHarmonics2

```swift title="Declaration"
case sphericalHarmonics2
```

### sphericalHarmonics3

```swift title="Declaration"
case sphericalHarmonics3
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
public static func < (lhs: GeometryAttributeName, rhs: GeometryAttributeName) -> Bool
```

### sphericalHarmonics

```swift title="Declaration"
public static func sphericalHarmonics(_ degree: Int) -> GeometryAttributeName
```

Returns the spherical harmonics attribute for the given band.

### uvChannel

```swift title="Declaration"
public static func uvChannel(_ channel: Int) -> GeometryAttributeName
```

Returns the UV attribute for the given texture channel.

## Type Aliases

### RawValue

```swift title="Declaration"
public typealias RawValue = String
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/Core/GeometryAttributeName.swift` and module `ThreeGeometries`.

