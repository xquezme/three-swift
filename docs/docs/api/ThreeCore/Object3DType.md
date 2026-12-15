---
title: "Object3DType"
sidebar_label: "Object3DType"
description: "Built-in Object3D type names."
---

```swift title="Declaration"
public enum Object3DType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
CustomStringConvertible
```

Built-in `Object3D` type names.

Use `custom(_:)` for application-specific subclasses. String literals resolve
to the matching built-in case or to `custom(_:)`.

## Enumeration Cases

### object3D

```swift title="Declaration"
case object3D
```

### group

```swift title="Declaration"
case group
```

### scene

```swift title="Declaration"
case scene
```

### mesh

```swift title="Declaration"
case mesh
```

### instancedMesh

```swift title="Declaration"
case instancedMesh
```

### batchedMesh

```swift title="Declaration"
case batchedMesh
```

### skinnedMesh

```swift title="Declaration"
case skinnedMesh
```

### bone

```swift title="Declaration"
case bone
```

### line

```swift title="Declaration"
case line
```

### lineSegments

```swift title="Declaration"
case lineSegments
```

### lineLoop

```swift title="Declaration"
case lineLoop
```

### points

```swift title="Declaration"
case points
```

### sprite

```swift title="Declaration"
case sprite
```

### camera

```swift title="Declaration"
case camera
```

### perspectiveCamera

```swift title="Declaration"
case perspectiveCamera
```

### orthographicCamera

```swift title="Declaration"
case orthographicCamera
```

### arrayCamera

```swift title="Declaration"
case arrayCamera
```

### cubeCamera

```swift title="Declaration"
case cubeCamera
```

### stereoCamera

```swift title="Declaration"
case stereoCamera
```

### light

```swift title="Declaration"
case light
```

### ambientLight

```swift title="Declaration"
case ambientLight
```

### directionalLight

```swift title="Declaration"
case directionalLight
```

### hemisphereLight

```swift title="Declaration"
case hemisphereLight
```

### pointLight

```swift title="Declaration"
case pointLight
```

### spotLight

```swift title="Declaration"
case spotLight
```

### rectAreaLight

```swift title="Declaration"
case rectAreaLight
```

### lightProbe

```swift title="Declaration"
case lightProbe
```

### lod

```swift title="Declaration"
case lod
```

### clippingGroup

```swift title="Declaration"
case clippingGroup
```

### sky

```swift title="Declaration"
case sky
```

### skyMesh

```swift title="Declaration"
case skyMesh
```

### waterMesh

```swift title="Declaration"
case waterMesh
```

### water2Mesh

```swift title="Declaration"
case water2Mesh
```

### sunLight

```swift title="Declaration"
case sunLight
```

### gaussianSplat

```swift title="Declaration"
case gaussianSplat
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
public static func < (lhs: Object3DType, rhs: Object3DType) -> Bool
```

## Type Aliases

### RawValue

```swift title="Declaration"
public typealias RawValue = String
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/Object3DType.swift` and module `ThreeCore`.

