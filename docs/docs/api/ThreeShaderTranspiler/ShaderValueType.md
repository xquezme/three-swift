---
title: "ShaderValueType"
sidebar_label: "ShaderValueType"
description: "The GLSL value types supported in shader interface declarations."
---

```swift title="Declaration"
public enum ShaderValueType: String, Equatable, Sendable
```

The GLSL value types supported in shader interface declarations.

## Enumeration Cases

### float

```swift title="Declaration"
case float
```

A single-precision floating-point scalar.

### int

```swift title="Declaration"
case int
```

A signed integer scalar.

### uint

```swift title="Declaration"
case uint
```

An unsigned integer scalar.

### bool

```swift title="Declaration"
case bool
```

A boolean scalar.

### vec2

```swift title="Declaration"
case vec2
```

A two-component floating-point vector.

### vec3

```swift title="Declaration"
case vec3
```

A three-component floating-point vector.

### vec4

```swift title="Declaration"
case vec4
```

A four-component floating-point vector.

### ivec2

```swift title="Declaration"
case ivec2
```

A two-component signed integer vector.

### ivec3

```swift title="Declaration"
case ivec3
```

A three-component signed integer vector.

### ivec4

```swift title="Declaration"
case ivec4
```

A four-component signed integer vector.

### uvec2

```swift title="Declaration"
case uvec2
```

A two-component unsigned integer vector.

### uvec3

```swift title="Declaration"
case uvec3
```

A three-component unsigned integer vector.

### uvec4

```swift title="Declaration"
case uvec4
```

A four-component unsigned integer vector.

### bvec2

```swift title="Declaration"
case bvec2
```

A two-component boolean vector.

### bvec3

```swift title="Declaration"
case bvec3
```

A three-component boolean vector.

### bvec4

```swift title="Declaration"
case bvec4
```

A four-component boolean vector.

### mat2

```swift title="Declaration"
case mat2
```

A two-by-two floating-point matrix.

### mat2x3

```swift title="Declaration"
case mat2x3
```

A two-column, three-row floating-point matrix.

### mat2x4

```swift title="Declaration"
case mat2x4
```

A two-column, four-row floating-point matrix.

### mat3x2

```swift title="Declaration"
case mat3x2
```

A three-column, two-row floating-point matrix.

### mat3

```swift title="Declaration"
case mat3
```

A three-by-three floating-point matrix.

### mat3x4

```swift title="Declaration"
case mat3x4
```

A three-column, four-row floating-point matrix.

### mat4x2

```swift title="Declaration"
case mat4x2
```

A four-column, two-row floating-point matrix.

### mat4x3

```swift title="Declaration"
case mat4x3
```

A four-column, three-row floating-point matrix.

### mat4

```swift title="Declaration"
case mat4
```

A four-by-four floating-point matrix.

### sampler1D

```swift title="Declaration"
case sampler1D
```

A one-dimensional texture sampler.

### sampler2D

```swift title="Declaration"
case sampler2D
```

A two-dimensional texture sampler.

### samplerCube

```swift title="Declaration"
case samplerCube
```

A cube-map texture sampler.

### sampler3D

```swift title="Declaration"
case sampler3D
```

A three-dimensional texture sampler.

### sampler2DArray

```swift title="Declaration"
case sampler2DArray
```

A two-dimensional array texture sampler.

### sampler1DShadow

```swift title="Declaration"
case sampler1DShadow
```

A one-dimensional shadow sampler.

### sampler2DShadow

```swift title="Declaration"
case sampler2DShadow
```

A two-dimensional shadow sampler.

### samplerCubeShadow

```swift title="Declaration"
case samplerCubeShadow
```

A cube-map shadow sampler.

### sampler2DArrayShadow

```swift title="Declaration"
case sampler2DArrayShadow
```

A two-dimensional array shadow sampler.

### sampler2DMS

```swift title="Declaration"
case sampler2DMS
```

A multisampled two-dimensional texture sampler.

### sampler2DMSArray

```swift title="Declaration"
case sampler2DMSArray
```

A multisampled two-dimensional array texture sampler.

### isampler2D

```swift title="Declaration"
case isampler2D
```

A signed integer two-dimensional texture sampler.

### isampler3D

```swift title="Declaration"
case isampler3D
```

A signed integer three-dimensional texture sampler.

### isamplerCube

```swift title="Declaration"
case isamplerCube
```

A signed integer cube-map texture sampler.

### isampler2DArray

```swift title="Declaration"
case isampler2DArray
```

A signed integer two-dimensional array texture sampler.

### isampler2DMS

```swift title="Declaration"
case isampler2DMS
```

A signed integer multisampled two-dimensional texture sampler.

### isampler2DMSArray

```swift title="Declaration"
case isampler2DMSArray
```

A signed integer multisampled array texture sampler.

### usampler2D

```swift title="Declaration"
case usampler2D
```

An unsigned integer two-dimensional texture sampler.

### usampler3D

```swift title="Declaration"
case usampler3D
```

An unsigned integer three-dimensional texture sampler.

### usamplerCube

```swift title="Declaration"
case usamplerCube
```

An unsigned integer cube-map texture sampler.

### usampler2DArray

```swift title="Declaration"
case usampler2DArray
```

An unsigned integer two-dimensional array texture sampler.

### usampler2DMS

```swift title="Declaration"
case usampler2DMS
```

An unsigned integer multisampled two-dimensional texture sampler.

### usampler2DMSArray

```swift title="Declaration"
case usampler2DMSArray
```

An unsigned integer multisampled array texture sampler.

### image2D

```swift title="Declaration"
case image2D
```

A two-dimensional image.

### image3D

```swift title="Declaration"
case image3D
```

A three-dimensional image.

### imageCube

```swift title="Declaration"
case imageCube
```

A cube-map image.

### image2DArray

```swift title="Declaration"
case image2DArray
```

A two-dimensional array image.

### iimage2D

```swift title="Declaration"
case iimage2D
```

A signed integer two-dimensional image.

### iimage3D

```swift title="Declaration"
case iimage3D
```

A signed integer three-dimensional image.

### iimageCube

```swift title="Declaration"
case iimageCube
```

A signed integer cube-map image.

### iimage2DArray

```swift title="Declaration"
case iimage2DArray
```

A signed integer two-dimensional array image.

### uimage2D

```swift title="Declaration"
case uimage2D
```

An unsigned integer two-dimensional image.

### uimage3D

```swift title="Declaration"
case uimage3D
```

An unsigned integer three-dimensional image.

### uimageCube

```swift title="Declaration"
case uimageCube
```

An unsigned integer cube-map image.

### uimage2DArray

```swift title="Declaration"
case uimage2DArray
```

An unsigned integer two-dimensional array image.

## Properties

### isSampler

```swift title="Declaration"
public var isSampler: Bool
```

Whether this type is a texture sampler excluded from uniform buffers.

### isImage

```swift title="Declaration"
public var isImage: Bool
```

Whether this type is a texture image excluded from uniform buffers.

### isOpaque

```swift title="Declaration"
public var isOpaque: Bool
```

Whether this type is an opaque resource excluded from uniform buffers.

Defined in `Packages/ThreeFoundation/Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

