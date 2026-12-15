---
title: "TextureNode"
sidebar_label: "TextureNode"
description: "Samples a two-dimensional texture."
---

```swift title="Declaration"
open class TextureNode: UniformNode
```

Samples a two-dimensional texture.

## Initializers

### init

```swift title="Declaration"
public init(
    _ texture: Texture? = nil,
    uvNode: Node? = nil,
    levelNode: Node? = nil,
    biasNode: Node? = nil,
)
```

Creates a texture node.

## Properties

### texture

```swift title="Declaration"
public var texture: Texture?
```

The texture to sample.

### uvNode

```swift title="Declaration"
public var uvNode: Node
```

The texture coordinates node.

### levelNode

```swift title="Declaration"
public var levelNode: Node?
```

An optional mip level node.

### biasNode

```swift title="Declaration"
public var biasNode: Node?
```

An optional mip bias node.

### isTextureNode

```swift title="Declaration"
public var isTextureNode: Bool
```

Whether this object is a texture node.

### is3D

```swift title="Declaration"
public var is3D: Bool = false
```

Whether this node samples a 3D texture instead of a 2D texture.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### depthAwareBlend

```swift title="Declaration"
public func depthAwareBlend(
    _ blendNode: TextureNode,
    _ depthNode: TextureNode,
    near: Float,
    far: Float,
    blendColor: Color = Color(0xffffff),
    edgeRadius: Float = 2,
    edgeStrength: Float = 2,
    logarithmicDepth: Bool = false,
) -> Node
```

Performs a depth-aware blend between a base scene and a secondary effect.

### depthAwareBlur

```swift title="Declaration"
public func depthAwareBlur(
    _ depthNode: TextureNode,
    _ directionNode: Node,
    near: Float,
    far: Float,
    sharpness: Node? = nil,
    radius: Node? = nil,
    logarithmicDepth: Bool = false,
) -> Node
```

Applies one separable, depth-aware blur pass to a texture node.

### motionBlur

```swift title="Declaration"
public func motionBlur(_ velocity: Node, _ numSamples: Int = 16) -> Node
```

Applies a multi-sample motion blur to a texture node.

### lensDirt

```swift title="Declaration"
public func lensDirt(
    _ dirtTextureNode: TextureNode,
    _ intensity: Node? = nil,
    aspect: Float = 1,
) -> Node
```

Applies a lens dirt effect by multiplying blurred scene color and a dirt texture.

### hashBlur

```swift title="Declaration"
public func hashBlur(
    _ bluramount: Node? = nil,
    repeats: Int = 45,
    premultipliedAlpha: Bool = false,
) -> Node
```

Applies a random-tap hash blur to a texture node.

### boxBlur

```swift title="Declaration"
public func boxBlur(
    size: Int = 1,
    separation: Int = 1,
    premultipliedAlpha: Bool = false,
) -> Node
```

Applies a single-pass box blur to a texture node.

### radialBlur

```swift title="Declaration"
public func radialBlur(
    center: Node? = nil,
    weight: Float = 0.9,
    decay: Float = 0.95,
    count: Int = 32,
    exposure: Float = 5,
    premultipliedAlpha: Bool = false,
) -> Node
```

Applies a radial screen-space blur around a center point.

### gaussianBlur

```swift title="Declaration"
public func gaussianBlur(
    _ directionNode: Node? = nil,
    sigma: Int = 4,
    premultipliedAlpha: Bool = false,
) -> Node
```

Applies one separable Gaussian blur pass to a texture node.

### premultipliedGaussianBlur

```swift title="Declaration"
public func premultipliedGaussianBlur(_ directionNode: Node? = nil, sigma: Int = 4) -> Node
```

Deprecated premultiplied-alpha Gaussian blur wrapper.

### bilateralBlur

```swift title="Declaration"
public func bilateralBlur(
    direction: Node? = nil,
    sigma: Int = 4,
    sigmaColor: Float = 0.1,
) -> Node
```

Applies one separable bilateral blur pass to a texture node.

### rgbShift

```swift title="Declaration"
public func rgbShift(_ amount: Node? = nil, _ angle: Node? = nil) -> Node
```

Separates and offsets red, green, and blue channels for an RGB shift effect.

### chromaticAberration

```swift title="Declaration"
public func chromaticAberration(
    strength: Node? = nil,
    center: Node? = nil,
    scale: Node? = nil,
) -> Node
```

Applies chromatic aberration by sampling red, green, and blue channels at scaled UVs.

### sobel

```swift title="Declaration"
public func sobel() -> Node
```

Applies Sobel edge detection to a texture node and returns gradient magnitude.

### transition

```swift title="Declaration"
public func transition(
    _ textureNodeB: TextureNode,
    _ mixTextureNode: TextureNode,
    _ mixRatio: Node,
    _ threshold: Node,
    _ useTexture: Node,
) -> Node
```

Creates a transition between two texture nodes with an optional transition mask texture.

### sharpen

```swift title="Declaration"
public func sharpen(
    sharpness: Node? = nil,
    denoise: Node? = nil,
) -> Node
```

Applies contrast-adaptive RCAS sharpening to a texture node.

### colorBleeding

```swift title="Declaration"
public func colorBleeding(amount: Node? = nil) -> Node
```

Applies horizontal CRT color bleeding to a texture node.

### denoise

```swift title="Declaration"
public func denoise(
    depthNode: TextureNode,
    normalNode: TextureNode? = nil,
    lumaPhi: Node? = nil,
    depthPhi: Node? = nil,
    normalPhi: Node? = nil,
    radius: Int = 5,
) -> Node
```

Applies a 16-tap bilateral denoise to a texture node using luminance, depth, and normal weights.

### fxaa

```swift title="Declaration"
public func fxaa() -> Node
```

Applies a luminance-edge FXAA-style anti-aliasing filter to a texture node.

### smaa

```swift title="Declaration"
public func smaa() -> Node
```

Applies a morphological luminance-edge anti-aliasing filter to a texture node.

### afterImage

```swift title="Declaration"
public func afterImage(
    _ previous: TextureNode,
    damp: Node? = nil,
) -> Node
```

Combines a current frame texture node with a previous frame texture node for an after-image trail.

### parallaxBarrierPass

```swift title="Declaration"
public func parallaxBarrierPass(_ right: TextureNode) -> Node
```

Combines left and right texture nodes using alternating scanline rows for a parallax barrier display.

### stereoPass

```swift title="Declaration"
public func stereoPass(_ right: TextureNode) -> Node
```

Combines left and right texture nodes side by side for a stereoscopic display.

### anaglyphPass

```swift title="Declaration"
public func anaglyphPass(
    _ right: TextureNode,
    algorithm: AnaglyphAlgorithm = .DUBOIS,
    colorMode: AnaglyphColorMode = .RED_CYAN,
) -> Node
```

Combines left and right texture nodes using anaglyph color matrices.

### dof

```swift title="Declaration"
public func dof(
    depthNode: TextureNode,
    focusDistance: Node? = nil,
    bokehScale: Node? = nil,
) -> Node
```

Applies a depth-based disc blur to a color texture node.

### godrays

```swift title="Declaration"
public func godrays(
    sunPosition: Node? = nil,
    density: Node? = nil,
    decay: Node? = nil,
    weight: Node? = nil,
    exposure: Node? = nil,
    samples: Int = 16,
) -> Node
```

Applies radial god-ray accumulation toward a sun position over a texture node.

### fsr1

```swift title="Declaration"
public func fsr1(sharpness: Node? = nil) -> Node
```

Applies a sharpened spatial upscale filter to a texture node.

### temporalReproject

```swift title="Declaration"
public func temporalReproject(
    history: TextureNode,
    damp: Node? = nil,
) -> Node
```

Blends current and history texture frames using a configurable damp factor.

### taau

```swift title="Declaration"
public func taau(
    history: TextureNode,
    damp: Node? = nil,
) -> Node
```

Applies a temporal anti-aliasing upscale blend between current and history texture nodes.

### traa

```swift title="Declaration"
public func traa(
    history: TextureNode,
    damp: Node? = nil,
) -> Node
```

Applies temporal reprojection anti-aliasing with neighborhood color clamping.

### recurrentDenoise

```swift title="Declaration"
public func recurrentDenoise(
    depthNode: TextureNode,
    normalNode: TextureNode? = nil,
    history: TextureNode? = nil,
    radius: Int = 5,
) -> Node
```

Applies recurrent denoising by combining a denoised frame with an optional history texture.

### retroPass

```swift title="Declaration"
public func retroPass(
    pixelSize: Int = 4,
    colorLevels: Node? = nil,
) -> Node
```

Applies pixelation and color posterization to a texture node.

### oitPass

```swift title="Declaration"
public func oitPass(accum: TextureNode, revealage: TextureNode) -> Node
```

Composites weighted blended OIT accumulation and revealage textures over a beauty texture.

### ssgi

```swift title="Declaration"
public func ssgi(
    depthNode: TextureNode,
    normalNode: TextureNode,
    radius: Node? = nil,
    intensity: Node? = nil,
) -> Node
```

Applies a depth- and normal-aware screen-space global illumination bounce over texture nodes.

### sss

```swift title="Declaration"
public func sss(
    depthNode: TextureNode,
    thickness: Node? = nil,
    tint: Node? = nil,
) -> Node
```

Applies a depth-thickness screen-space subsurface scattering tint over texture nodes.

### softParticles

```swift title="Declaration"
public func softParticles(
    opacity: Node? = nil,
    distance: Node? = nil,
    contrast: Node? = nil,
    cameraNear: Float,
    cameraFar: Float,
) -> Node
```

Computes a soft-particle opacity node from scene depth and view-space position.

### sampleCurrentDepth

```swift title="Declaration"
public func sampleCurrentDepth(
    _ positionTexel: Node,
    near: Float,
    far: Float,
    reversedDepth: Bool = false,
    logarithmicDepth: Bool = false,
) -> StructNode
```

Samples the 3x3 neighborhood of a depth texel and returns closest/farthest depth.

### samplePreviousDepth

```swift title="Declaration"
public func samplePreviousDepth(
    _ uvCoord: Node,
    previousCameraProjectionMatrixInverse: Node,
    previousCameraWorldMatrix: Node,
    cameraWorldMatrixInverse: Node,
    cameraNearFar: Node,
    orthographic: Bool = false,
    logarithmicDepth: Bool = false,
) -> Node
```

Samples the previous depth buffer and reprojects it into the current view.

### sampler

```swift title="Declaration"
public func sampler() -> TextureNode
```

Returns this sampler node.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/AccessorNodes.swift` and module `ThreeNodes`.

