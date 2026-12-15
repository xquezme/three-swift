---
title: "NodeType"
sidebar_label: "NodeType"
description: "Data type names used by the node system."
---

```swift title="Declaration"
public enum NodeType: Sendable
```

Data type names used by the node system.

## Properties

### boolean

```swift title="Declaration"
public static let boolean = "bool"
/// Integer type name.
```

Boolean type name.

### integer

```swift title="Declaration"
public static let integer = "int"
/// Unsigned integer type name.
```

### unsignedInteger

```swift title="Declaration"
public static let unsignedInteger = "uint"
/// Float type name.
```

### float

```swift title="Declaration"
public static let float = "float"
/// Two-dimensional float vector type name.
```

### vector2

```swift title="Declaration"
public static let vector2 = "vec2"
/// Three-dimensional float vector type name.
```

### vector3

```swift title="Declaration"
public static let vector3 = "vec3"
/// Four-dimensional float vector type name.
```

### vector4

```swift title="Declaration"
public static let vector4 = "vec4"
/// Two-by-two matrix type name.
```

### matrix2

```swift title="Declaration"
public static let matrix2 = "mat2"
/// Three-by-three matrix type name.
```

### matrix3

```swift title="Declaration"
public static let matrix3 = "mat3"
/// Four-by-four matrix type name.
```

### matrix4

```swift title="Declaration"
public static let matrix4 = "mat4"
}
```

## Methods

### from

```swift title="Declaration"
public static func from(length: Int) -> String?
```

Returns the node data type for a component count.

### length

```swift title="Declaration"
public static func length(of type: String) -> Int
```

Returns the number of scalar components for a node type.

### component

```swift title="Declaration"
public static func component(of type: String) -> String
```

Returns the scalar component type for a node type.

### memoryLength

```swift title="Declaration"
public static func memoryLength(of type: String) -> Int
```

Returns the MSL-style memory length in four-byte elements.

### alignment

```swift title="Declaration"
public static func alignment(of type: String) -> Int
```

Returns the alignment requirement in four-byte elements.

### infer

```swift title="Declaration"
public static func infer(from value: Any?) -> String?
```

Infers a node type name from a Swift value.

### value

```swift title="Declaration"
public static func value(for type: String, params: [Any] = []) -> Any?
```

Creates a default Swift value for a node type.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

