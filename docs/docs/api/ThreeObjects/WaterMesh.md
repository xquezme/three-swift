---
title: "WaterMesh"
sidebar_label: "WaterMesh"
description: "A node-style reflective water mesh with flowing normals and Fresnel scattering."
---

```swift title="Declaration"
public final class WaterMesh: Mesh
```

A node-style reflective water mesh with flowing normals and Fresnel scattering.

```js
const water = new WaterMesh( geometry, { waterNormals: texture, alpha: 1 } );
scene.add( water );
```

```swift
let water = WaterMesh(geometry: PlaneGeometry(10, 10), options: .init(alpha: 1))
scene.add(water)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for the node-style water mesh.

#### Properties

##### resolutionScale

```swift title="Declaration"
public var resolutionScale: Float
```

##### alpha

```swift title="Declaration"
public var alpha: Float
```

##### size

```swift title="Declaration"
public var size: Float
```

##### sunColor

```swift title="Declaration"
public var sunColor: Color
```

##### sunDirection

```swift title="Declaration"
public var sunDirection: Vector3
```

##### waterColor

```swift title="Declaration"
public var waterColor: Color
```

##### distortionScale

```swift title="Declaration"
public var distortionScale: Float
```

## Initializers

### init

```swift title="Declaration"
public init(geometry: BufferGeometry, options: Options = Options())
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### isWaterMesh

```swift title="Declaration"
public let isWaterMesh: Bool = true
```

Whether this object is a node-style water mesh.

### resolutionScale

```swift title="Declaration"
public var resolutionScale: Float
```

The reflection resolution scale.

### waterNormals

```swift title="Declaration"
public var waterNormals: Texture
```

The water normal map texture.

### alpha

```swift title="Declaration"
public var alpha: Float
```

The water opacity.

### size

```swift title="Declaration"
public var size: Float
```

The noise sampling size.

### sunColor

```swift title="Declaration"
public var sunColor: Color
```

The sun tint color.

### sunDirection

```swift title="Declaration"
public var sunDirection: Vector3
```

The sun direction.

### waterColor

```swift title="Declaration"
public var waterColor: Color
```

The water scatter color.

### distortionScale

```swift title="Declaration"
public var distortionScale: Float
```

The normal distortion scale.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    uniform mat4 textureMatrix;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform sampler2D mirrorSampler;
```

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/Lights/WaterMesh.swift` and module `ThreeObjects`.

