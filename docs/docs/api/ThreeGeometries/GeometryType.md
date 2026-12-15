---
title: "GeometryType"
sidebar_label: "GeometryType"
description: "Built-in geometry type names."
---

```swift title="Declaration"
public enum GeometryType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
CustomStringConvertible
```

Built-in geometry type names.

Use `custom(_:)` for application-specific subclasses. String literals resolve
to the matching built-in case or to `custom(_:)`.

## Enumeration Cases

### bufferGeometry

```swift title="Declaration"
case bufferGeometry
```

### instancedBufferGeometry

```swift title="Declaration"
case instancedBufferGeometry
```

### boxGeometry

```swift title="Declaration"
case boxGeometry
```

### capsuleGeometry

```swift title="Declaration"
case capsuleGeometry
```

### circleGeometry

```swift title="Declaration"
case circleGeometry
```

### coneGeometry

```swift title="Declaration"
case coneGeometry
```

### cylinderGeometry

```swift title="Declaration"
case cylinderGeometry
```

### dodecahedronGeometry

```swift title="Declaration"
case dodecahedronGeometry
```

### edgesGeometry

```swift title="Declaration"
case edgesGeometry
```

### extrudeGeometry

```swift title="Declaration"
case extrudeGeometry
```

### icosahedronGeometry

```swift title="Declaration"
case icosahedronGeometry
```

### latheGeometry

```swift title="Declaration"
case latheGeometry
```

### loftGeometry

```swift title="Declaration"
case loftGeometry
```

### octahedronGeometry

```swift title="Declaration"
case octahedronGeometry
```

### parametricGeometry

```swift title="Declaration"
case parametricGeometry
```

### planeGeometry

```swift title="Declaration"
case planeGeometry
```

### polyhedronGeometry

```swift title="Declaration"
case polyhedronGeometry
```

### ringGeometry

```swift title="Declaration"
case ringGeometry
```

### roundedBoxGeometry

```swift title="Declaration"
case roundedBoxGeometry
```

### shapeGeometry

```swift title="Declaration"
case shapeGeometry
```

### sphereGeometry

```swift title="Declaration"
case sphereGeometry
```

### teapotGeometry

```swift title="Declaration"
case teapotGeometry
```

### tetrahedronGeometry

```swift title="Declaration"
case tetrahedronGeometry
```

### torusGeometry

```swift title="Declaration"
case torusGeometry
```

### torusKnotGeometry

```swift title="Declaration"
case torusKnotGeometry
```

### tubeGeometry

```swift title="Declaration"
case tubeGeometry
```

### wireframeGeometry

```swift title="Declaration"
case wireframeGeometry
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
public static func < (lhs: GeometryType, rhs: GeometryType) -> Bool
```

## Type Aliases

### RawValue

```swift title="Declaration"
public typealias RawValue = String
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/Core/GeometryType.swift` and module `ThreeGeometries`.

