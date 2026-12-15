---
title: "Node"
sidebar_label: "Node"
description: "Base class for all nodes in a node graph."
---

```swift title="Declaration"
open class Node: EventDispatcher
```

Base class for all nodes in a node graph.

## Initializers

### init

```swift title="Declaration"
public init(_ nodeType: String? = nil)
```

Creates a node with an optional result type.

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The unique node identifier.

### nodeType

```swift title="Declaration"
public var nodeType: String?
```

The node result type, such as `float` or `vec3`.

### updateType

```swift title="Declaration"
public var updateType: NodeUpdateType = .none
```

The update timing of `update(_:)`.

### updateBeforeType

```swift title="Declaration"
public var updateBeforeType: NodeUpdateType = .none
```

The update timing of `updateBefore(_:)`.

### updateAfterType

```swift title="Declaration"
public var updateAfterType: NodeUpdateType = .none
```

The update timing of `updateAfter(_:)`.

### version

```swift title="Declaration"
public var version = 0
```

The node version, incremented by `needsUpdate`.

### name

```swift title="Declaration"
public var name = ""
/// Whether the node is global and declared once.
```

The optional node name.

### global

```swift title="Declaration"
public var global = false
```

### parents

```swift title="Declaration"
public var parents = false
```

Whether parents are tracked during the build.

### assignable

```swift title="Declaration"
public var assignable = false
```

Whether the node can be assigned.

### stackTrace

```swift title="Declaration"
public var stackTrace: String?
```

An optional debugging stack trace.

### isNode

```swift title="Declaration"
public var isNode: Bool
```

Whether this object is a node.

### type

```swift title="Declaration"
public var type: String
```

The node class name.

### uuid

```swift title="Declaration"
public var uuid: String
```

The node UUID, created lazily.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Setting this property to `true` increments the node version.

### x

```swift title="Declaration"
public var x: Node
```

The x component.

### y

```swift title="Declaration"
public var y: Node
```

The y component.

### z

```swift title="Declaration"
public var z: Node
```

The z component.

### w

```swift title="Declaration"
public var w: Node
```

The w component.

### r

```swift title="Declaration"
public var r: Node
```

The red component.

### g

```swift title="Declaration"
public var g: Node
```

The green component.

### b

```swift title="Declaration"
public var b: Node
```

The blue component.

### a

```swift title="Declaration"
public var a: Node
```

The alpha component.

### xy

```swift title="Declaration"
public var xy: Node
```

The xy swizzle.

### xz

```swift title="Declaration"
public var xz: Node
```

The xz swizzle.

### yz

```swift title="Declaration"
public var yz: Node
```

The yz swizzle.

### xyz

```swift title="Declaration"
public var xyz: Node
```

The xyz swizzle.

### rgb

```swift title="Declaration"
public var rgb: Node
```

The rgb swizzle.

### rgba

```swift title="Declaration"
public var rgba: Node
```

The rgba swizzle.

### st

```swift title="Declaration"
public var st: Node
```

The st swizzle.

## Methods

### isCacheable

```swift title="Declaration"
open func isCacheable(_ builder: NodeBuilder) -> Bool
```

Whether the node allows temporary caching in a variable.

### customCacheKey

```swift title="Declaration"
open func customCacheKey() -> Int
```

Returns a custom component of the node cache key.

### childNodes

```swift title="Declaration"
open func childNodes() -> [Node]
```

Returns the child nodes referenced by this node.

### getChildren

```swift title="Declaration"
public func getChildren() -> [Node]
```

Returns child nodes for traversal.

### traverse

```swift title="Declaration"
public func traverse(_ callback: (Node) -> Void)
```

Traverses this node and its children in depth-first order.

### getCacheKey

```swift title="Declaration"
public func getCacheKey(force: Bool = false) -> Int
```

Returns the node cache key with optional forced recomputation.

### getHash

```swift title="Declaration"
open func getHash(_ builder: NodeBuilder) -> String
```

Returns the node hash used to share equal nodes.

### element

```swift title="Declaration"
open func element(_ index: Int) -> ArrayElementNode
```

Returns an element of an array-like node by index.

### element (2)

```swift title="Declaration"
open func element(_ index: Node) -> ArrayElementNode
```

Returns an element of an array-like node by index node.

### getScope

```swift title="Declaration"
open func getScope() -> Node
```

Returns the node scope.

### getUpdateType

```swift title="Declaration"
open func getUpdateType(_ frame: NodeFrame? = nil) -> NodeUpdateType
```

Returns the update type for this node.

### getUpdateBeforeType

```swift title="Declaration"
open func getUpdateBeforeType(_ frame: NodeFrame? = nil) -> NodeUpdateType
```

Returns the before-update type for this node.

### getUpdateAfterType

```swift title="Declaration"
open func getUpdateAfterType(_ frame: NodeFrame? = nil) -> NodeUpdateType
```

Returns the after-update type for this node.

### getNodeType

```swift title="Declaration"
open func getNodeType(_ builder: NodeBuilder) -> String
```

Returns the node result type.

### getElementType

```swift title="Declaration"
open func getElementType(_ builder: NodeBuilder) -> String
```

Returns the scalar element type of this node.

### getMemberType

```swift title="Declaration"
open func getMemberType(_ builder: NodeBuilder, _ name: String) -> String
```

Returns a member type for structures.

### isGlobal

```swift title="Declaration"
open func isGlobal(_ builder: NodeBuilder) -> Bool
```

Returns whether this node is global.

### toAssignable

```swift title="Declaration"
open func toAssignable() -> Self
```

Marks this node as assignable and returns it.

### onUpdate

```swift title="Declaration"
public func onUpdate(
    _ callback: @escaping (NodeFrame) -> Void,
    _ updateType: NodeUpdateType = .frame,
) -> Self
```

Installs an update callback and update type.

### onFrameUpdate

```swift title="Declaration"
public func onFrameUpdate(_ callback: @escaping (NodeFrame) -> Void) -> Self
```

Installs a per-frame update callback.

### onRenderUpdate

```swift title="Declaration"
public func onRenderUpdate(_ callback: @escaping (NodeFrame) -> Void) -> Self
```

Installs a per-render update callback.

### onObjectUpdate

```swift title="Declaration"
public func onObjectUpdate(_ callback: @escaping (NodeFrame) -> Void) -> Self
```

Installs a per-object update callback.

### update

```swift title="Declaration"
open func update(_ frame: NodeFrame)
```

Invokes the node update callback.

### updateBefore

```swift title="Declaration"
open func updateBefore(_ frame: NodeFrame)
```

Invokes the node before-update callback.

### updateAfter

```swift title="Declaration"
open func updateAfter(_ frame: NodeFrame)
```

Invokes the node after-update callback.

### setup

```swift title="Declaration"
open func setup(_ builder: NodeBuilder) -> Node?
```

Prepares output nodes during the setup stage.

### analyze

```swift title="Declaration"
open func analyze(_ builder: NodeBuilder, _ output: Node? = nil)
```

Analyzes the node graph during the analyze stage.

### generate

```swift title="Declaration"
open func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Generates the shader snippet for this node.

Subclasses return an expression in the node's natural type. The builder converts it to a
requested output type and records any compiler diagnostics.

### build

```swift title="Declaration"
public func build(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Builds this node and returns a shader snippet formatted for `outputType`.

### dispose

```swift title="Declaration"
public func dispose()
```

Dispatches the `dispose` event.

### atomicLoad

```swift title="Declaration"
public func atomicLoad() -> AtomicFunctionNode
```

Loads an atomic value from a buffer element.

### atomicStore

```swift title="Declaration"
public func atomicStore(_ valueNode: Node) -> AtomicFunctionNode
```

Stores an atomic value in a buffer element.

### atomicAdd

```swift title="Declaration"
public func atomicAdd(_ valueNode: Node) -> AtomicFunctionNode
```

Adds to an atomic buffer element.

### atomicSub

```swift title="Declaration"
public func atomicSub(_ valueNode: Node) -> AtomicFunctionNode
```

Subtracts from an atomic buffer element.

### atomicMax

```swift title="Declaration"
public func atomicMax(_ valueNode: Node) -> AtomicFunctionNode
```

Stores the maximum of an atomic element and a value.

### atomicMin

```swift title="Declaration"
public func atomicMin(_ valueNode: Node) -> AtomicFunctionNode
```

Stores the minimum of an atomic element and a value.

### atomicAnd

```swift title="Declaration"
public func atomicAnd(_ valueNode: Node) -> AtomicFunctionNode
```

Stores the bitwise and of an atomic element and a value.

### atomicOr

```swift title="Declaration"
public func atomicOr(_ valueNode: Node) -> AtomicFunctionNode
```

Stores the bitwise or of an atomic element and a value.

### atomicXor

```swift title="Declaration"
public func atomicXor(_ valueNode: Node) -> AtomicFunctionNode
```

Stores the bitwise xor of an atomic element and a value.

### subgroupBallot

```swift title="Declaration"
public func subgroupBallot() -> SubgroupFunctionNode
```

Returns a four-word ballot mask of a subgroup predicate.

### subgroupAdd

```swift title="Declaration"
public func subgroupAdd() -> SubgroupFunctionNode
```

Reduces a value by addition across a subgroup.

### subgroupInclusiveAdd

```swift title="Declaration"
public func subgroupInclusiveAdd() -> SubgroupFunctionNode
```

Computes an inclusive prefix sum across a subgroup.

### subgroupExclusiveAdd

```swift title="Declaration"
public func subgroupExclusiveAdd() -> SubgroupFunctionNode
```

Computes an exclusive prefix sum across a subgroup.

### subgroupMul

```swift title="Declaration"
public func subgroupMul() -> SubgroupFunctionNode
```

Reduces a value by multiplication across a subgroup.

### subgroupInclusiveMul

```swift title="Declaration"
public func subgroupInclusiveMul() -> SubgroupFunctionNode
```

Computes an inclusive prefix product across a subgroup.

### subgroupExclusiveMul

```swift title="Declaration"
public func subgroupExclusiveMul() -> SubgroupFunctionNode
```

Computes an exclusive prefix product across a subgroup.

### subgroupAnd

```swift title="Declaration"
public func subgroupAnd() -> SubgroupFunctionNode
```

Reduces values by bitwise and across a subgroup.

### subgroupOr

```swift title="Declaration"
public func subgroupOr() -> SubgroupFunctionNode
```

Reduces values by bitwise or across a subgroup.

### subgroupXor

```swift title="Declaration"
public func subgroupXor() -> SubgroupFunctionNode
```

Reduces values by bitwise xor across a subgroup.

### subgroupMin

```swift title="Declaration"
public func subgroupMin() -> SubgroupFunctionNode
```

Returns the minimum value across a subgroup.

### subgroupMax

```swift title="Declaration"
public func subgroupMax() -> SubgroupFunctionNode
```

Returns the maximum value across a subgroup.

### subgroupAll

```swift title="Declaration"
public func subgroupAll() -> SubgroupFunctionNode
```

Returns true when a predicate is true for every active lane in a subgroup.

### subgroupAny

```swift title="Declaration"
public func subgroupAny() -> SubgroupFunctionNode
```

Returns true when a predicate is true for any active lane in a subgroup.

### subgroupBroadcastFirst

```swift title="Declaration"
public func subgroupBroadcastFirst() -> SubgroupFunctionNode
```

Broadcasts a value from the first active lane in a subgroup.

### subgroupBroadcast

```swift title="Declaration"
public func subgroupBroadcast(_ lane: Node) -> SubgroupFunctionNode
```

Broadcasts a value from a specific lane in a subgroup.

### subgroupShuffle

```swift title="Declaration"
public func subgroupShuffle(_ lane: Node) -> SubgroupFunctionNode
```

Reads a value from a specific lane in a subgroup.

### subgroupShuffleXor

```swift title="Declaration"
public func subgroupShuffleXor(_ mask: Node) -> SubgroupFunctionNode
```

Reads a value from a lane selected by xoring the current lane with a mask.

### subgroupShuffleUp

```swift title="Declaration"
public func subgroupShuffleUp(_ delta: Node) -> SubgroupFunctionNode
```

Reads a value from a lower lane selected by subtracting a delta.

### subgroupShuffleDown

```swift title="Declaration"
public func subgroupShuffleDown(_ delta: Node) -> SubgroupFunctionNode
```

Reads a value from a higher lane selected by adding a delta.

### sepia

```swift title="Declaration"
public func sepia() -> Node
```

Applies sepia color grading to a color node.

### circle

```swift title="Declaration"
public func circle(_ scale: Node? = nil, _ softness: Node? = nil) -> Node
```

Returns a radial gradient from center (white) to edges (black).

### bleach

```swift title="Declaration"
public func bleach(_ opacity: Node? = nil) -> Node
```

Applies a bleach bypass color effect to a color node.

### dotScreen

```swift title="Declaration"
public func dotScreen(
    angle: Node? = nil,
    scale: Node? = nil,
    screenSize: Node? = nil,
) -> Node
```

Applies a dot-screen halftone pattern to a color node.

### scanlines

```swift title="Declaration"
public func scanlines(
    intensity: Node? = nil,
    count: Node? = nil,
    speed: Node? = nil,
    coord: Node? = nil,
    time: Node? = nil,
) -> Node
```

Applies animated CRT scanlines to a color node.

### vignette

```swift title="Declaration"
public func vignette(
    intensity: Node? = nil,
    smoothness: Node? = nil,
    coord: Node? = nil,
) -> Node
```

Applies a radial CRT vignette to a color node.

### film

```swift title="Declaration"
public func film(
    intensity: Node? = nil,
    uvNode: Node? = nil,
    time: Node? = nil,
) -> Node
```

Applies a procedural film grain effect to a color node.

### lut3D

```swift title="Declaration"
public func lut3D(
    _ lutNode: TextureNode,
    size: Float,
    intensity: Node? = nil,
) -> Node
```

Applies a 3D lookup table color grading effect to a color node.

### ggxReflectionSample

```swift title="Declaration"
public func ggxReflectionSample(
    _ V: Node,
    _ roughness: Node,
    _ metalness: Node,
    _ albedo: Node,
    _ Xi: Node,
    f0: Node? = nil,
    f90: Node? = nil,
) -> StructNode
```

Importance-samples the GGX/VNDF specular lobe.

### bumpNormal

```swift title="Declaration"
public func bumpNormal() -> Node
```

Builds a screen-space bump normal from a world-space height field.

```js
const normal = bumpNormal( height );
```

```swift
let normal = bumpNormal(height)
```

### barrelUV

```swift title="Declaration"
public func barrelUV(_ curvature: Node? = nil) -> Node
```

Creates barrel-distorted UV coordinates for CRT display effects.

### barrelMask

```swift title="Declaration"
public func barrelMask() -> Node
```

Returns 1 inside the 0...1 UV range and 0 outside it.

### bayer16

```swift title="Declaration"
public func bayer16() -> Node
```

Samples a generated 16x16 Bayer matrix texture at the supplied UV.

### bayerDither

```swift title="Declaration"
public func bayerDither(_ steps: Node? = nil, screenPos: Node? = nil, screenSize: Node? = nil) -> Node
```

Applies a 4x4 Bayer dither offset to a color node.

### mxHextileComputeBlendWeights

```swift title="Declaration"
public func mxHextileComputeBlendWeights(
    tileWeights: Node,
    falloff: Node,
) -> Node
```

Computes MaterialX hextile blend weights from luminance and tile weights.

```js
const weights = mxHextileComputeBlendWeights( luminanceWeights, tileWeights, falloff );
```

```swift
let weights = mxHextileComputeBlendWeights(luminanceWeights: l, tileWeights: t, falloff: f)
```

### mxHextileCoord

```swift title="Declaration"
public func mxHextileCoord(
    rotation: Node,
    rotationRange: Node,
    scale: Node,
    scaleRange: Node,
    offset: Node,
    offsetRange: Node,
) -> (coords: [Node], ddx: [Node], ddy: [Node], weights: Node)
```

Computes three rotated/scaled hextile samples, derivatives, and blend weights.

```js
const sample = mxHextileCoord( coord, rotation, rotationRange, scale, scaleRange, offset, offsetRange );
```

```swift
let sample = mxHextileCoord(coord: c, rotation: r, rotationRange: rr, scale: s, scaleRange: sr, offset: o, offsetRange: or)
```

### RaymarchingBox

```swift title="Declaration"
public func RaymarchingBox(
    _ callback: @escaping (RaymarchingBoxSample, NodeBuilder) -> Void
) -> RaymarchingBoxNode
```

Performs raymarching in a unit box with a per-step callback.

```js
RaymarchingBox( count, ( { positionRay } ) => {
    // sample density at positionRay
} );
```

```swift
let finalColor = vec4(0).toVar()
let box = RaymarchingBoxNode(steps: 32) { sample, builder in
    let density = sample.positionRay.length()
    _ = builder.build(finalColor.assign(vec4(density)), "void")
}
```

- Parameters:
  - steps: The number of marching steps.
  - callback: The closure that runs at each step.
- Returns: A node that emits the raymarch loop.

### nodeObject

```swift title="Declaration"
public func nodeObject() -> Node
```

Returns this node unchanged.

### nodeObjectAssignable

```swift title="Declaration"
public func nodeObjectAssignable() -> Node
```

Returns an assignable node, copying constants to avoid shared mutation.

### bindAnalyticNoise

```swift title="Declaration"
public func bindAnalyticNoise(seed: Int = 0) -> FunctionNode
```

Returns a function that samples texture-free analytic R2 noise.

### uniform

```swift title="Declaration"
public static func uniform(_ value: Any, _ nodeType: String? = nil) -> Node
```

Creates a uniform node backed by a Swift value.

### normalFlat

```swift title="Declaration"
public static func normalFlat() -> Node
```

Creates a node for the flat view-space normal derived from derivatives.

### float

```swift title="Declaration"
public func float() -> Node
```

Converts a node to float.

### int

```swift title="Declaration"
public func int() -> Node
```

Converts a node to int.

### uint

```swift title="Declaration"
public func uint() -> Node
```

Converts a node to unsigned int.

### bool

```swift title="Declaration"
public func bool() -> Node
```

Converts a node to boolean.

### vec2

```swift title="Declaration"
public func vec2(_ y: Node) -> Vector2Node
```

Creates a vec2 node from component nodes.

### vec2 (2)

```swift title="Declaration"
public func vec2(_ y: Float) -> Vector2Node
```

Creates a vec2 node from a node and a scalar component.

### vec2 (3)

```swift title="Declaration"
public func vec2() -> Node
```

Broadcasts a scalar node to vec2.

### vec3

```swift title="Declaration"
public func vec3(_ y: Node, _ z: Node) -> Vector3Node
```

Creates a vec3 node from component nodes.

### vec3 (2)

```swift title="Declaration"
public func vec3(_ y: Node, _ z: Float) -> Vector3Node
```

Creates a vec3 node from two nodes and a scalar.

### vec3 (3)

```swift title="Declaration"
public func vec3(_ y: Float, _ z: Node) -> Vector3Node
```

Creates a vec3 node from a node, a scalar, and a node.

### vec3 (4)

```swift title="Declaration"
public func vec3(_ y: Float, _ z: Float) -> Vector3Node
```

Creates a vec3 node from a node, two scalars.

### vec3 (5)

```swift title="Declaration"
public func vec3() -> Node
```

Broadcasts a scalar node to vec3.

### vec4

```swift title="Declaration"
public func vec4(_ y: Node, _ z: Node, _ w: Node) -> Vector4Node
```

Creates a vec4 node from component nodes.

### vec4 (2)

```swift title="Declaration"
public func vec4(_ w: Float) -> Vector4Node
```

Creates a vec4 node from a vec3 node and a scalar alpha.

### vec4 (3)

```swift title="Declaration"
public func vec4(_ w: Node) -> Vector4Node
```

Creates a vec4 node from a vec3 node and an alpha node.

### vec4 (4)

```swift title="Declaration"
public func vec4() -> Node
```

Broadcasts a scalar node to vec4.

### ivec2

```swift title="Declaration"
public func ivec2() -> Node
```

Broadcasts an integer node to ivec2.

### ivec3

```swift title="Declaration"
public func ivec3() -> Node
```

Broadcasts an integer node to ivec3.

### ivec4

```swift title="Declaration"
public func ivec4() -> Node
```

Broadcasts an integer node to ivec4.

### uvec2

```swift title="Declaration"
public func uvec2(_ y: Node) -> Node
```

Creates a uvec2 node from component nodes.

### uvec2 (2)

```swift title="Declaration"
public func uvec2() -> Node
```

Broadcasts an unsigned integer node to uvec2.

### uvec3

```swift title="Declaration"
public func uvec3() -> Node
```

Broadcasts an unsigned integer node to uvec3.

### uvec4

```swift title="Declaration"
public func uvec4() -> Node
```

Broadcasts an unsigned integer node to uvec4.

### bvec2

```swift title="Declaration"
public func bvec2(_ y: Node) -> Node
```

Creates a bvec2 node from boolean nodes.

### bvec2 (2)

```swift title="Declaration"
public func bvec2() -> Node
```

Broadcasts a boolean node to bvec2.

### bvec3

```swift title="Declaration"
public func bvec3(_ y: Node, _ z: Node) -> Node
```

Creates a bvec3 node from boolean nodes.

### bvec3 (2)

```swift title="Declaration"
public func bvec3() -> Node
```

Broadcasts a boolean node to bvec3.

### bvec4

```swift title="Declaration"
public func bvec4(_ y: Node, _ z: Node, _ w: Node) -> Node
```

Creates a bvec4 node from boolean nodes.

### bvec4 (2)

```swift title="Declaration"
public func bvec4() -> Node
```

Broadcasts a boolean node to bvec4.

### mat3

```swift title="Declaration"
public func mat3(_ column1: Node, _ column2: Node) -> Node
```

Creates a mat3 node from three column vector nodes.

### mat3 (2)

```swift title="Declaration"
public func mat3() -> Node
```

Creates a mat3 node from a node.

### mat4

```swift title="Declaration"
public func mat4() -> Node
```

Creates a mat4 node from a node.

### color

```swift title="Declaration"
public func color() -> Node
```

Converts a node to color.

### texture

```swift title="Declaration"
public func texture() -> TextureNode
```

Creates a texture node without a texture value; assign one before rendering.

### varying

```swift title="Declaration"
public func varying(_ name: String = "") -> VaryingNode
```

Creates a varying node.

### convert

```swift title="Declaration"
public func convert(_ types: String) -> ConvertNode
```

Converts a node to another type.

### stack

```swift title="Declaration"
public func stack() -> Node
```

Adds a node to the evaluation graph for its side effects and returns it.

### pow2

```swift title="Declaration"
public func pow2() -> Node
```

Returns a number raised to the power of two.

### pow3

```swift title="Declaration"
public func pow3() -> Node
```

Returns a number raised to the power of three.

### pow4

```swift title="Declaration"
public func pow4() -> Node
```

Returns a number raised to the power of four.

### refract

```swift title="Declaration"
public func refract(_ normal: Node, _ eta: Float) -> Node
```

Computes a refraction vector with a scalar ratio.

### ivec2 (2)

```swift title="Declaration"
public static func ivec2(_ x: Int, _ y: Int) -> Node
```

Creates an ivec2 node from integer components.

### ivec2 (3)

```swift title="Declaration"
public static func ivec2(_ x: Int) -> Node
```

Broadcasts an integer scalar to ivec2.

### ivec3 (2)

```swift title="Declaration"
public static func ivec3(_ x: Int, _ y: Int, _ z: Int) -> Node
```

Creates an ivec3 node from integer components.

### ivec3 (3)

```swift title="Declaration"
public static func ivec3(_ x: Int) -> Node
```

Broadcasts an integer scalar to ivec3.

### ivec4 (2)

```swift title="Declaration"
public static func ivec4(_ x: Int, _ y: Int, _ z: Int, _ w: Int) -> Node
```

Creates an ivec4 node from integer components.

### ivec4 (3)

```swift title="Declaration"
public static func ivec4(_ x: Int) -> Node
```

Broadcasts an integer scalar to ivec4.

### uvec2 (3)

```swift title="Declaration"
public static func uvec2(_ x: UInt, _ y: UInt) -> Node
```

Creates a uvec2 node from unsigned components.

### uvec2 (4)

```swift title="Declaration"
public static func uvec2(_ x: UInt) -> Node
```

Broadcasts an unsigned integer scalar to uvec2.

### uvec3 (2)

```swift title="Declaration"
public static func uvec3(_ x: UInt, _ y: UInt, _ z: UInt) -> Node
```

Creates a uvec3 node from unsigned components.

### uvec3 (3)

```swift title="Declaration"
public static func uvec3(_ x: UInt) -> Node
```

Broadcasts an unsigned integer scalar to uvec3.

### uvec4 (2)

```swift title="Declaration"
public static func uvec4(_ x: UInt, _ y: UInt, _ z: UInt, _ w: UInt) -> Node
```

Creates a uvec4 node from unsigned components.

### uvec4 (3)

```swift title="Declaration"
public static func uvec4(_ x: UInt) -> Node
```

Broadcasts an unsigned integer scalar to uvec4.

### bvec2 (3)

```swift title="Declaration"
public static func bvec2(_ x: Bool, _ y: Bool) -> Node
```

Creates a bvec2 node from boolean components.

### bvec2 (4)

```swift title="Declaration"
public static func bvec2(_ x: Bool) -> Node
```

Broadcasts a boolean scalar to bvec2.

### bvec3 (3)

```swift title="Declaration"
public static func bvec3(_ x: Bool, _ y: Bool, _ z: Bool) -> Node
```

Creates a bvec3 node from boolean components.

### bvec3 (4)

```swift title="Declaration"
public static func bvec3(_ x: Bool) -> Node
```

Broadcasts a boolean scalar to bvec3.

### bvec4 (3)

```swift title="Declaration"
public static func bvec4(_ x: Bool, _ y: Bool, _ z: Bool, _ w: Bool) -> Node
```

Creates a bvec4 node from boolean components.

### bvec4 (4)

```swift title="Declaration"
public static func bvec4(_ x: Bool) -> Node
```

Broadcasts a boolean scalar to bvec4.

### add

```swift title="Declaration"
public func add(_ other: Node) -> Node
```

Adds another node.

### add (2)

```swift title="Declaration"
public func add(_ value: Float) -> Node
```

Adds a scalar.

### sub

```swift title="Declaration"
public func sub(_ other: Node) -> Node
```

Subtracts another node.

### sub (2)

```swift title="Declaration"
public func sub(_ value: Float) -> Node
```

Subtracts a scalar.

### mul

```swift title="Declaration"
public func mul(_ other: Node) -> Node
```

Multiplies by another node.

### mul (2)

```swift title="Declaration"
public func mul(_ value: Float) -> Node
```

Multiplies by a scalar.

### div

```swift title="Declaration"
public func div(_ other: Node) -> Node
```

Divides by another node.

### div (2)

```swift title="Declaration"
public func div(_ value: Float) -> Node
```

Divides by a scalar.

### mod

```swift title="Declaration"
public func mod(_ other: Node) -> Node
```

Computes the remainder with another node.

### mod (2)

```swift title="Declaration"
public func mod(_ value: Float) -> Node
```

Computes the remainder with a scalar.

### negate

```swift title="Declaration"
public func negate() -> Node
```

Negates the node.

### equal

```swift title="Declaration"
public func equal(_ other: Node) -> Node
```

Tests equality.

### equal (2)

```swift title="Declaration"
public func equal(_ value: Float) -> Node
```

Tests equality with a scalar.

### notEqual

```swift title="Declaration"
public func notEqual(_ other: Node) -> Node
```

Tests inequality.

### notEqual (2)

```swift title="Declaration"
public func notEqual(_ value: Float) -> Node
```

Tests inequality with a scalar.

### lessThan

```swift title="Declaration"
public func lessThan(_ other: Node) -> Node
```

Tests less-than.

### lessThan (2)

```swift title="Declaration"
public func lessThan(_ value: Float) -> Node
```

Tests less-than with a scalar.

### greaterThan

```swift title="Declaration"
public func greaterThan(_ other: Node) -> Node
```

Tests greater-than.

### greaterThan (2)

```swift title="Declaration"
public func greaterThan(_ value: Float) -> Node
```

Tests greater-than with a scalar.

### lessThanEqual

```swift title="Declaration"
public func lessThanEqual(_ other: Node) -> Node
```

Tests less-than-or-equal.

### lessThanEqual (2)

```swift title="Declaration"
public func lessThanEqual(_ value: Float) -> Node
```

Tests less-than-or-equal with a scalar.

### greaterThanEqual

```swift title="Declaration"
public func greaterThanEqual(_ other: Node) -> Node
```

Tests greater-than-or-equal.

### greaterThanEqual (2)

```swift title="Declaration"
public func greaterThanEqual(_ value: Float) -> Node
```

Tests greater-than-or-equal with a scalar.

### and

```swift title="Declaration"
public func and(_ other: Node) -> Node
```

Logical and.

### or

```swift title="Declaration"
public func or(_ other: Node) -> Node
```

Logical or.

### not

```swift title="Declaration"
public func not() -> Node
```

Logical not.

### xor

```swift title="Declaration"
public func xor(_ other: Node) -> Node
```

Logical exclusive-or.

### bitAnd

```swift title="Declaration"
public func bitAnd(_ other: Node) -> Node
```

Bitwise and.

### bitOr

```swift title="Declaration"
public func bitOr(_ other: Node) -> Node
```

Bitwise or.

### bitXor

```swift title="Declaration"
public func bitXor(_ other: Node) -> Node
```

Bitwise xor.

### bitNot

```swift title="Declaration"
public func bitNot() -> Node
```

Bitwise not.

### shiftLeft

```swift title="Declaration"
public func shiftLeft(_ other: Node) -> Node
```

Shifts left.

### shiftRight

```swift title="Declaration"
public func shiftRight(_ other: Node) -> Node
```

Shifts right.

### assign

```swift title="Declaration"
public func assign(_ source: Node) -> AssignNode
```

Assigns a source node to this node.

### assign (2)

```swift title="Declaration"
public func assign(_ value: Float) -> AssignNode
```

Assigns a scalar to this node.

### addAssign

```swift title="Declaration"
public func addAssign(_ other: Node) -> AssignNode
```

Adds and assigns a node.

### addAssign (2)

```swift title="Declaration"
public func addAssign(_ value: Float) -> AssignNode
```

Adds and assigns a scalar.

### subAssign

```swift title="Declaration"
public func subAssign(_ other: Node) -> AssignNode
```

Subtracts and assigns a node.

### subAssign (2)

```swift title="Declaration"
public func subAssign(_ value: Float) -> AssignNode
```

Subtracts and assigns a scalar.

### mulAssign

```swift title="Declaration"
public func mulAssign(_ other: Node) -> AssignNode
```

Multiplies and assigns a node.

### mulAssign (2)

```swift title="Declaration"
public func mulAssign(_ value: Float) -> AssignNode
```

Multiplies and assigns a scalar.

### divAssign

```swift title="Declaration"
public func divAssign(_ other: Node) -> AssignNode
```

Divides and assigns a node.

### divAssign (2)

```swift title="Declaration"
public func divAssign(_ value: Float) -> AssignNode
```

Divides and assigns a scalar.

### modAssign

```swift title="Declaration"
public func modAssign(_ other: Node) -> AssignNode
```

Modulo and assign.

### modAssign (2)

```swift title="Declaration"
public func modAssign(_ value: Float) -> AssignNode
```

Modulo and assign.

### abs

```swift title="Declaration"
public func abs() -> Node
```

Returns the absolute value.

### sign

```swift title="Declaration"
public func sign() -> Node
```

Returns the sign.

### floor

```swift title="Declaration"
public func floor() -> Node
```

Returns the floor.

### ceil

```swift title="Declaration"
public func ceil() -> Node
```

Returns the ceiling.

### fract

```swift title="Declaration"
public func fract() -> Node
```

Returns the fractional part.

### sqrt

```swift title="Declaration"
public func sqrt() -> Node
```

Returns the square root.

### inverseSqrt

```swift title="Declaration"
public func inverseSqrt() -> Node
```

Returns the inverse square root.

### sin

```swift title="Declaration"
public func sin() -> Node
```

Returns the sine.

### cos

```swift title="Declaration"
public func cos() -> Node
```

Returns the cosine.

### tan

```swift title="Declaration"
public func tan() -> Node
```

Returns the tangent.

### asin

```swift title="Declaration"
public func asin() -> Node
```

Returns the arc sine.

### acos

```swift title="Declaration"
public func acos() -> Node
```

Returns the arc cosine.

### atan

```swift title="Declaration"
public func atan() -> Node
```

Returns the arc tangent.

### atan (2)

```swift title="Declaration"
public func atan(_ other: Node) -> Node
```

Returns the two-argument arc tangent.

### sinh

```swift title="Declaration"
public func sinh() -> Node
```

Returns the hyperbolic sine.

### cosh

```swift title="Declaration"
public func cosh() -> Node
```

Returns the hyperbolic cosine.

### tanh

```swift title="Declaration"
public func tanh() -> Node
```

Returns the hyperbolic tangent.

### asinh

```swift title="Declaration"
public func asinh() -> Node
```

Returns the inverse hyperbolic sine.

### acosh

```swift title="Declaration"
public func acosh() -> Node
```

Returns the inverse hyperbolic cosine.

### atanh

```swift title="Declaration"
public func atanh() -> Node
```

Returns the inverse hyperbolic tangent.

### cbrt

```swift title="Declaration"
public func cbrt() -> Node
```

Returns the cube root.

### increment

```swift title="Declaration"
public func increment() -> Node
```

Increments a variable node and returns its pre-mutation value.

### incrementBefore

```swift title="Declaration"
public func incrementBefore() -> Node
```

Increments a variable node and returns its post-mutation value.

### decrement

```swift title="Declaration"
public func decrement() -> Node
```

Decrements a variable node and returns its pre-mutation value.

### decrementBefore

```swift title="Declaration"
public func decrementBefore() -> Node
```

Decrements a variable node and returns its post-mutation value.

### exp

```swift title="Declaration"
public func exp() -> Node
```

Returns e raised to the input power.

### exp2

```swift title="Declaration"
public func exp2() -> Node
```

Returns 2 raised to the input power.

### log

```swift title="Declaration"
public func log() -> Node
```

Returns the natural logarithm.

### log2

```swift title="Declaration"
public func log2() -> Node
```

Returns the base-2 logarithm.

### round

```swift title="Declaration"
public func round() -> Node
```

Returns the rounded value.

### trunc

```swift title="Declaration"
public func trunc() -> Node
```

Returns the truncated value.

### reciprocal

```swift title="Declaration"
public func reciprocal() -> Node
```

Returns the reciprocal.

### oneMinus

```swift title="Declaration"
public func oneMinus() -> Node
```

Returns one minus the value.

### degrees

```swift title="Declaration"
public func degrees() -> Node
```

Returns the degrees value.

### radians

```swift title="Declaration"
public func radians() -> Node
```

Returns the radians value.

### normalize

```swift title="Declaration"
public func normalize() -> Node
```

Normalizes the node.

### length

```swift title="Declaration"
public func length() -> Node
```

Returns the length.

### lengthSq

```swift title="Declaration"
public func lengthSq() -> Node
```

Returns the squared length.

### distance

```swift title="Declaration"
public func distance(_ other: Node) -> Node
```

Returns the distance to another node.

### dot

```swift title="Declaration"
public func dot(_ other: Node) -> Node
```

Returns the dot product.

### cross

```swift title="Declaration"
public func cross(_ other: Node) -> Node
```

Returns the cross product.

### pow

```swift title="Declaration"
public func pow(_ other: Node) -> Node
```

Raises to a power.

### pow (2)

```swift title="Declaration"
public func pow(_ value: Float) -> Node
```

Raises to a scalar power.

### mix

```swift title="Declaration"
public func mix(_ other: Node, _ t: Node) -> Node
```

Mixes with another node by a factor.

### mix (2)

```swift title="Declaration"
public func mix(_ other: Node, _ t: Float) -> Node
```

Mixes with another node by a scalar factor.

### clamp

```swift title="Declaration"
public func clamp(_ low: Node, _ high: Node) -> Node
```

Clamps between two nodes.

### clamp (2)

```swift title="Declaration"
public func clamp(_ low: Float, _ high: Float) -> Node
```

Clamps between scalar bounds.

### saturate

```swift title="Declaration"
public func saturate() -> Node
```

Clamps to the unit range.

### min

```swift title="Declaration"
public func min(_ other: Node) -> Node
```

Returns the minimum with another node.

### min (2)

```swift title="Declaration"
public func min(_ value: Float) -> Node
```

Returns the minimum with a scalar.

### max

```swift title="Declaration"
public func max(_ other: Node) -> Node
```

Returns the maximum with another node.

### max (2)

```swift title="Declaration"
public func max(_ value: Float) -> Node
```

Returns the maximum with a scalar.

### step

```swift title="Declaration"
public func step(_ edge: Node) -> Node
```

Steps by an edge.

### step (2)

```swift title="Declaration"
public func step(_ edge: Float) -> Node
```

Steps by a scalar edge.

### smoothstep

```swift title="Declaration"
public func smoothstep(_ low: Node, _ high: Node) -> Node
```

Smooth-steps between bounds.

### reflect

```swift title="Declaration"
public func reflect(_ normal: Node) -> Node
```

Reflects about a normal.

### refract (2)

```swift title="Declaration"
public func refract(_ normal: Node, _ eta: Node) -> Node
```

Refracts through a normal.

### difference

```swift title="Declaration"
public func difference(_ other: Node) -> Node
```

Returns the absolute difference to another node.

### all

```swift title="Declaration"
public func all() -> Node
```

Tests whether all components are true.

### any

```swift title="Declaration"
public func any() -> Node
```

Tests whether any component is true.

### dFdx

```swift title="Declaration"
public func dFdx() -> Node
```

Returns the screen-space x derivative.

### dFdy

```swift title="Declaration"
public func dFdy() -> Node
```

Returns the screen-space y derivative.

### fwidth

```swift title="Declaration"
public func fwidth() -> Node
```

Returns the derivative width.

### transpose

```swift title="Declaration"
public func transpose() -> Node
```

Transposes a matrix.

### determinant

```swift title="Declaration"
public func determinant() -> Node
```

Returns the matrix determinant.

### inverse

```swift title="Declaration"
public func inverse() -> Node
```

Returns the matrix inverse.

### faceForward

```swift title="Declaration"
public func faceForward(_ viewDir: Node, _ ref: Node) -> Node
```

Faces a direction.

### transformDirection

```swift title="Declaration"
public func transformDirection(_ matrix: Node) -> Node
```

Transforms a direction by a matrix.

### toFloat

```swift title="Declaration"
public func toFloat() -> Node
```

Converts to float.

### toInt

```swift title="Declaration"
public func toInt() -> Node
```

Converts to int.

### toUint

```swift title="Declaration"
public func toUint() -> Node
```

Converts to unsigned int.

### toBool

```swift title="Declaration"
public func toBool() -> Node
```

Converts to bool.

### toVec2

```swift title="Declaration"
public func toVec2() -> Node
```

Converts to vec2.

### toVec3

```swift title="Declaration"
public func toVec3() -> Node
```

Converts to vec3.

### toVec4

```swift title="Declaration"
public func toVec4() -> Node
```

Converts to vec4.

### toColor

```swift title="Declaration"
public func toColor() -> Node
```

Converts to color.

### toVar

```swift title="Declaration"
public func toVar(_ name: String? = nil) -> VarNode
```

Declares a mutable variable holding this node.

### toConst

```swift title="Declaration"
public func toConst(_ name: String? = nil) -> VarNode
```

Declares a read-only variable holding this node.

### toVarying

```swift title="Declaration"
public func toVarying(_ name: String = "") -> VaryingNode
```

Interpolates this node between stages.

### select

```swift title="Declaration"
public func select(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode
```

Selects this value when the current node condition is true.

### cond

```swift title="Declaration"
public func cond(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode
```

Alias for `select`.

### split

```swift title="Declaration"
public func split(_ components: String) -> SplitNode
```

Extracts a swizzle from this node.

### get

```swift title="Declaration"
public func get(_ member: String) -> MemberNode
```

Returns a member node for a structure member name.

### F_Schlick

```swift title="Declaration"
public func F_Schlick(f90: Node, dotVH: Node) -> Node
```

Evaluates the Epic optimized Schlick Fresnel approximation.

```js
const fresnel = F_Schlick( { f0: float( 0.04 ), f90: float( 1 ), dotVH: float( 0.6 ) } );
```

```swift
let fresnel = F_Schlick(f0: float(0.04), f90: float(1), dotVH: float(0.6))
```

### D_GGX

```swift title="Declaration"
public func D_GGX(dotNH: Node) -> Node
```

Evaluates the GGX normal distribution function.

```js
const D = D_GGX( { alpha: float( 0.5 ), dotNH: float( 0.9 ) } );
```

```swift
let D = D_GGX(alpha: float(0.5), dotNH: float(0.9))
```

### D_GGX_Anisotropic

```swift title="Declaration"
public func D_GGX_Anisotropic(
    alphaB: Node,
    dotNH: Node,
    dotTH: Node,
    dotBH: Node,
) -> Node
```

Evaluates the anisotropic GGX normal distribution function.

```js
const D = D_GGX_Anisotropic( { alphaT: float( 0.3 ), alphaB: float( 0.6 ), dotNH: float( 0.8 ), dotTH: float( 0.2 ), dotBH: float( 0.1 ) } );
```

```swift
let D = D_GGX_Anisotropic(alphaT: float(0.3), alphaB: float(0.6), dotNH: float(0.8), dotTH: float(0.2), dotBH: float(0.1))
```

### Schlick_to_F0

```swift title="Declaration"
public func Schlick_to_F0(f90: Node, dotVH: Node) -> Node
```

Inverts the classic Schlick Fresnel approximation to recover `f0`.

```js
const f0 = Schlick_to_F0( { f: vec3( 0.5 ), f90: float( 1 ), dotVH: float( 0.7 ) } );
```

```swift
let f0 = Schlick_to_F0(f: vec3(0.5, 0.5, 0.5), f90: float(1), dotVH: float(0.7))
```

### V_GGX_SmithCorrelated

```swift title="Declaration"
public func V_GGX_SmithCorrelated(dotNL: Node, dotNV: Node) -> Node
```

Evaluates the Smith-correlated GGX visibility term.

```js
const V = V_GGX_SmithCorrelated( { alpha: float( 0.5 ), dotNL: float( 0.8 ), dotNV: float( 0.6 ) } );
```

```swift
let V = V_GGX_SmithCorrelated(alpha: float(0.5), dotNL: float(0.8), dotNV: float(0.6))
```

### V_GGX_SmithCorrelated_Anisotropic

```swift title="Declaration"
public func V_GGX_SmithCorrelated_Anisotropic(
    alphaB: Node,
    dotTV: Node,
    dotBV: Node,
    dotTL: Node,
    dotBL: Node,
    dotNV: Node,
    dotNL: Node,
) -> Node
```

Evaluates the anisotropic Smith-correlated GGX visibility term.

```js
const V = V_GGX_SmithCorrelated_Anisotropic( { alphaT: float( 0.3 ), alphaB: float( 0.6 ), dotTV: float( 0.2 ), dotBV: float( 0.4 ), dotTL: float( 0.1 ), dotBL: float( 0.3 ), dotNV: float( 0.5 ), dotNL: float( 0.7 ) } );
```

```swift
let V = V_GGX_SmithCorrelated_Anisotropic(alphaT: float(0.3), alphaB: float(0.6), dotTV: float(0.2), dotBV: float(0.4), dotTL: float(0.1), dotBL: float(0.3), dotNV: float(0.5), dotNL: float(0.7))
```

### BRDF_Lambert

```swift title="Declaration"
public func BRDF_Lambert() -> Node
```

Evaluates the Lambertian diffuse BRDF.

```js
const color = BRDF_Lambert( { diffuseColor: vec3( 0.8, 0.4, 0.2 ) } );
```

```swift
let color = BRDF_Lambert(diffuseColor: vec3(0.8, 0.4, 0.2))
```

### BRDF_EON

```swift title="Declaration"
public func BRDF_EON(
    diffuseColor: Node,
    roughness: Node,
    normalView: Node? = nil,
    viewDirection: Node? = nil,
) -> Node
```

Evaluates the EON energy-preserving rough diffuse BRDF.

```js
const color = BRDF_EON( { lightDirection, diffuseColor: vec3( 0.8, 0.4, 0.2 ), roughness: float( 0.7 ), normalView, viewDirection } );
```

```swift
let color = BRDF_EON(lightDirection: lightDirection, diffuseColor: vec3(0.8, 0.4, 0.2), roughness: float(0.7), normalView: normalView, viewDirection: viewDirection)
```

### EON_DirectionalAlbedo

```swift title="Declaration"
public func EON_DirectionalAlbedo(
    roughness: Node,
    dotNV: Node,
) -> Node
```

Returns the directional albedo of the EON diffuse BRDF.

```js
const albedo = EON_DirectionalAlbedo( { diffuseColor: vec3( 0.8, 0.4, 0.2 ), roughness: float( 0.7 ), dotNV: float( 0.3 ) } );
```

```swift
let albedo = EON_DirectionalAlbedo(diffuseColor: vec3(0.8, 0.4, 0.2), roughness: float(0.7), dotNV: float(0.3))
```

### BRDF_GGX

```swift title="Declaration"
public func BRDF_GGX(
    f0: Node,
    f90: Node,
    roughness: Node,
    f: Node? = nil,
    normalView: Node? = nil,
    viewDirection: Node? = nil,
    iridescence: Node? = nil,
    anisotropyT: Node? = nil,
    anisotropyB: Node? = nil,
    alphaT: Node? = nil,
    useIridescence: Bool = false,
    useAnisotropy: Bool = false,
) -> Node
```

Evaluates the GGX specular BRDF.

```js
const brdf = BRDF_GGX( { lightDirection, f0: float( 0.04 ), f90: float( 1 ), roughness: float( 0.5 ), normalView, viewDirection } );
```

```swift
let brdf = BRDF_GGX(lightDirection: lightDirection, f0: float(0.04), f90: float(1), roughness: float(0.5), normalView: normalView, viewDirection: viewDirection)
```

### getDistanceAttenuation

```swift title="Declaration"
public func getDistanceAttenuation(
    cutoffDistance: Node,
    decayExponent: Node,
) -> Node
```

Returns the distance falloff of a point or spot light.

```js
const attenuation = getDistanceAttenuation( { lightDistance: float( 4 ), cutoffDistance: float( 10 ), decayExponent: float( 2 ) } );
```

```swift
let attenuation = getDistanceAttenuation(lightDistance: float(4), cutoffDistance: float(10), decayExponent: float(2))
```

### directPointLight

```swift title="Declaration"
public func directPointLight(
    lightVector: Node,
    cutoffDistance: Node,
    decayExponent: Node,
) -> (lightDirection: Node, lightColor: Node)
```

Computes the direction and attenuated color of a point light.

```js
const { lightDirection, lightColor } = directPointLight( { color, lightVector, cutoffDistance, decayExponent } );
```

```swift
let light = directPointLight(color: color, lightVector: lightVector, cutoffDistance: cutoffDistance, decayExponent: decayExponent)
```

### LTC_Uv

```swift title="Declaration"
public func LTC_Uv(V: Node, roughness: Node) -> Node
```

Computes the LUT coordinates for a linearly transformed cosine lookup.

```js
const uv = LTC_Uv( { N, V, roughness: float( 0.3 ) } );
```

```swift
let uv = LTC_Uv(N: N, V: V, roughness: float(0.3))
```

### LTC_Evaluate

```swift title="Declaration"
public func LTC_Evaluate(
    V: Node,
    P: Node,
    mInv: Node,
    p0: Node,
    p1: Node,
    p2: Node,
    p3: Node,
) -> Node
```

Evaluates a polygonal area light with linearly transformed cosines.

```js
const radiance = LTC_Evaluate( { N, V, P, mInv, p0, p1, p2, p3 } );
```

```swift
let radiance = LTC_Evaluate(N: N, V: V, P: P, mInv: mInv, p0: p0, p1: p1, p2: p2, p3: p3)
```

### LTC_Evaluate_Volume

```swift title="Declaration"
public func LTC_Evaluate_Volume(
    p0: Node,
    p1: Node,
    p2: Node,
    p3: Node,
) -> Node
```

Evaluates a polygonal area light for volumetric lighting.

```js
const radiance = LTC_Evaluate_Volume( { P, p0, p1, p2, p3 } );
```

```swift
let radiance = LTC_Evaluate_Volume(P: P, p0: p0, p1: p1, p2: p2, p3: p3)
```

### blendBurn

```swift title="Declaration"
public func blendBurn(_ blend: Node) -> Node
```

Darkens a base color using a blend color with a color-burn blend mode.

```js
const result = blendBurn( baseColor, blendColor );
```

```swift
let result = blendBurn(baseColor, blendColor)
```

### blendDodge

```swift title="Declaration"
public func blendDodge(_ blend: Node) -> Node
```

Lightens a base color using a blend color with a color-dodge blend mode.

```js
const result = blendDodge( baseColor, blendColor );
```

```swift
let result = blendDodge(baseColor, blendColor)
```

### blendScreen

```swift title="Declaration"
public func blendScreen(_ blend: Node) -> Node
```

Lightens a base color using a blend color with a screen blend mode.

```js
const result = blendScreen( baseColor, blendColor );
```

```swift
let result = blendScreen(baseColor, blendColor)
```

### blendOverlay

```swift title="Declaration"
public func blendOverlay(_ blend: Node) -> Node
```

Increases contrast using a blend color with an overlay blend mode.

```js
const result = blendOverlay( baseColor, blendColor );
```

```swift
let result = blendOverlay(baseColor, blendColor)
```

### blendColor

```swift title="Declaration"
public func blendColor(_ blend: Node) -> Node
```

Composites two RGBA colors with normal alpha blending.

```js
const result = blendColor( baseColor, blendColor );
```

```swift
let result = blendColor(baseColor, blendColor)
```

### luminance

```swift title="Declaration"
public func luminance(_ luminanceCoefficients: Node? = nil) -> Node
```

Computes the luminance of an RGB color.

```js
const value = luminance( vec3( 1, 0, 0 ), vec3( 0.2126, 0.7152, 0.0722 ) );
```

```swift
let value = luminance(vec3(1, 0, 0), vec3(0.2126, 0.7152, 0.0722))
```

### grayscale

```swift title="Declaration"
public func grayscale(_ luminanceCoefficients: Node? = nil) -> Node
```

Computes the grayscale luminance of an RGB color.

```js
const gray = grayscale( vec3( 1, 0, 0 ) );
```

```swift
let gray = grayscale(vec3(1, 0, 0))
```

### saturation

```swift title="Declaration"
public func saturation(
    _ adjustment: Node? = nil,
    _ luminanceCoefficients: Node? = nil,
) -> Node
```

Super-saturates or desaturates an RGB color.

```js
const result = saturation( colorNode, float( 0 ) );
```

```swift
let result = saturation(colorNode, float(0))
```

### vibrance

```swift title="Declaration"
public func vibrance(_ adjustment: Node? = nil) -> Node
```

Selectively enhances the intensity of less saturated RGB colors.

```js
const result = vibrance( vec3( 0.2, 0.5, 0.8 ), float( 0.5 ) );
```

```swift
let result = vibrance(vec3(0.2, 0.5, 0.8), float(0.5))
```

### hue

```swift title="Declaration"
public func hue(_ adjustment: Node? = nil) -> Node
```

Rotates the hue of an RGB color by an angle in radians.

```js
const rotated = hue( colorNode, float( Math.PI ) );
```

```swift
let rotated = hue(colorNode, float(Float.pi))
```

### cdl

```swift title="Declaration"
public func cdl(
    _ slope: Node? = nil,
    _ offset: Node? = nil,
    _ power: Node? = nil,
    _ saturation: Node? = nil,
    _ luminanceCoefficients: Node? = nil,
) -> Node
```

Applies a Color Decision List (CDL) grade to an RGBA color.

```js
const graded = cdl( colorNode, vec3( 1 ), vec3( 0 ), vec3( 1 ), float( 1 ) );
```

```swift
let graded = cdl(colorNode, vec3(1, 1, 1), vec3(0, 0, 0), vec3(1, 1, 1), float(1))
```

### posterize

```swift title="Declaration"
public func posterize(_ steps: Node) -> Node
```

Posterizes a value into a smaller number of steps.

```js
const result = posterize( float( 0.37 ), float( 4 ) );
```

```swift
let result = posterize(float(0.37), float(4))
```

### remap

```swift title="Declaration"
public func remap(
    _ inLowNode: Node,
    _ inHighNode: Node,
    _ outLowNode: Node? = nil,
    _ outHighNode: Node? = nil,
) -> Node
```

Remaps a value from one range into another range.

```js
const result = remap( float( 0.4 ), float( 0.3 ), float( 0.5 ) );
```

```swift
let result = remap(float(0.4), float(0.3), float(0.5))
```

### remapClamp

```swift title="Declaration"
public func remapClamp(
    _ inLowNode: Node,
    _ inHighNode: Node,
    _ outLowNode: Node? = nil,
    _ outHighNode: Node? = nil,
) -> Node
```

Remaps a value from one range into another range and clamps the result.

```js
const result = remapClamp( float( 20 ), float( 0 ), float( 10 ), float( 0 ), float( 1 ) );
```

```swift
let result = remapClamp(float(20), float(0), float(10), float(0), float(1))
```

### gain

```swift title="Declaration"
public func gain(_ k: Node) -> Node
```

Remaps the unit interval with a gain shape controlled by `k`.

```js
const result = gain( float( 0.2 ), float( 1 ) );
```

```swift
let result = gain(float(0.2), float(1))
```

### pcurve

```swift title="Declaration"
public func pcurve(_ a: Node, _ b: Node) -> Node
```

Remaps the unit interval with independent control of each side of the curve.

```js
const result = pcurve( float( 0.3 ), float( 2 ), float( 3 ) );
```

```swift
let result = pcurve(float(0.3), float(2), float(3))
```

### sRGBTransferEOTF

```swift title="Declaration"
public func sRGBTransferEOTF() -> Node
```

Converts an sRGB color to linear-sRGB.

```js
const linear = sRGBTransferEOTF( vec3( 0.5 ) );
```

```swift
let linear = sRGBTransferEOTF(vec3(0.5, 0.5, 0.5))
```

### sRGBTransferOETF

```swift title="Declaration"
public func sRGBTransferOETF() -> Node
```

Converts a linear-sRGB color to sRGB.

```js
const encoded = sRGBTransferOETF( vec3( 0.21404114 ) );
```

```swift
let encoded = sRGBTransferOETF(vec3(0.21404114, 0.21404114, 0.21404114))
```

### convertColorSpace

```swift title="Declaration"
public func convertColorSpace(
    _ sourceColorSpace: ColorSpace,
    _ targetColorSpace: ColorSpace,
) -> Node
```

Converts a color node from one color space to another.

```js
const linear = convertColorSpace( colorNode, SRGBColorSpace, LinearSRGBColorSpace );
```

```swift
let linear = convertColorSpace(colorNode, SRGBColorSpace, LinearSRGBColorSpace)
```

### workingToColorSpace

```swift title="Declaration"
public func workingToColorSpace(_ targetColorSpace: ColorSpace) -> Node
```

Converts a color node from the working color space to a target color space.

```js
const output = workingToColorSpace( colorNode, SRGBColorSpace );
```

```swift
let output = workingToColorSpace(colorNode, SRGBColorSpace)
```

### colorSpaceToWorking

```swift title="Declaration"
public func colorSpaceToWorking(_ sourceColorSpace: ColorSpace) -> Node
```

Converts a color node from a source color space to the working color space.

```js
const working = colorSpaceToWorking( colorNode, SRGBColorSpace );
```

```swift
let working = colorSpaceToWorking(colorNode, SRGBColorSpace)
```

### viewZToOrthographicDepth

```swift title="Declaration"
public func viewZToOrthographicDepth(_ near: Node, _ far: Node) -> Node
```

Converts a view-space Z value to an orthographic depth value.

### orthographicDepthToViewZ

```swift title="Declaration"
public func orthographicDepthToViewZ(_ near: Node, _ far: Node, reversed: Bool = false) -> Node
```

Converts an orthographic depth value to a view-space Z value.

### viewZToReversedOrthographicDepth

```swift title="Declaration"
public func viewZToReversedOrthographicDepth(_ near: Node, _ far: Node) -> Node
```

Converts a view-space Z value to a reversed orthographic depth value.

### viewZToPerspectiveDepth

```swift title="Declaration"
public func viewZToPerspectiveDepth(_ near: Node, _ far: Node) -> Node
```

Converts a view-space Z value to a perspective depth value.

### perspectiveDepthToViewZ

```swift title="Declaration"
public func perspectiveDepthToViewZ(_ near: Node, _ far: Node, reversed: Bool = false) -> Node
```

Converts a perspective depth value to a view-space Z value.

### viewZToReversedPerspectiveDepth

```swift title="Declaration"
public func viewZToReversedPerspectiveDepth(_ near: Node, _ far: Node) -> Node
```

Converts a view-space Z value to a reversed perspective depth value.

### viewZToLogarithmicDepth

```swift title="Declaration"
public func viewZToLogarithmicDepth(_ near: Node, _ far: Node) -> Node
```

Converts a view-space Z value to a logarithmic depth value.

### logarithmicDepthToViewZ

```swift title="Declaration"
public func logarithmicDepthToViewZ(_ near: Node, _ far: Node) -> Node
```

Converts a logarithmic depth value to a view-space Z value.

### getShIrradianceAt

```swift title="Declaration"
public func getShIrradianceAt(_ shCoefficients: Node) -> Node
```

Evaluates spherical harmonics irradiance for a unit normal.

### sinc

```swift title="Declaration"
public func sinc(_ k: Node) -> Node
```

Returns a phase-shifted sinus curve that starts and ends at zero.

### parabola

```swift title="Declaration"
public func parabola(_ k: Node) -> Node
```

Remaps the `[0, 1]` interval to `[0, 1]` with corners at zero and center at one.

### oscSine

```swift title="Declaration"
public func oscSine() -> Node
```

Returns a sine wave oscillation from a time value.

### oscSquare

```swift title="Declaration"
public func oscSquare() -> Node
```

Returns a square wave oscillation from a time value.

### oscTriangle

```swift title="Declaration"
public func oscTriangle() -> Node
```

Returns a triangle wave oscillation from a time value.

### oscSawtooth

```swift title="Declaration"
public func oscSawtooth() -> Node
```

Returns a sawtooth wave oscillation from a time value.

### rotate

```swift title="Declaration"
public func rotate(_ rotation: Node, _ order: String = "XYZ") -> RotateNode
```

Applies a rotation to a 2D or 3D position.

### bitcast

```swift title="Declaration"
public func bitcast(_ type: String) -> BitcastNode
```

Reinterprets the bits of a value in a new type.

### floatBitsToInt

```swift title="Declaration"
public func floatBitsToInt() -> BitcastNode
```

Reinterprets float bits as a signed integer.

### floatBitsToUint

```swift title="Declaration"
public func floatBitsToUint() -> BitcastNode
```

Reinterprets float bits as an unsigned integer.

### intBitsToFloat

```swift title="Declaration"
public func intBitsToFloat() -> BitcastNode
```

Reinterprets signed integer bits as a float.

### uintBitsToFloat

```swift title="Declaration"
public func uintBitsToFloat() -> BitcastNode
```

Reinterprets unsigned integer bits as a float.

### countTrailingZeros

```swift title="Declaration"
public func countTrailingZeros() -> BitcountNode
```

Counts consecutive zero bits from the least significant bit.

### countLeadingZeros

```swift title="Declaration"
public func countLeadingZeros() -> BitcountNode
```

Counts consecutive zero bits from the most significant bit.

### countOneBits

```swift title="Declaration"
public func countOneBits() -> BitcountNode
```

Counts set bits in an integer value.

### dot4U8Packed

```swift title="Declaration"
public func dot4U8Packed(_ b: Node) -> Node
```

Computes the dot product of four unsigned 8-bit components packed into each input.

### dot4I8Packed

```swift title="Declaration"
public func dot4I8Packed(_ b: Node) -> Node
```

Computes the dot product of four signed 8-bit components packed into each input.

### pack4xI8

```swift title="Declaration"
public func pack4xI8() -> Node
```

Packs the least significant 8 bits of four signed integers into a `uint`.

### pack4xI8Clamp

```swift title="Declaration"
public func pack4xI8Clamp() -> Node
```

Clamps four signed integers to the signed 8-bit range and packs them into a `uint`.

### pack4xU8

```swift title="Declaration"
public func pack4xU8() -> Node
```

Packs the least significant 8 bits of four unsigned integers into a `uint`.

### pack4xU8Clamp

```swift title="Declaration"
public func pack4xU8Clamp() -> Node
```

Clamps four unsigned integers to the unsigned 8-bit range and packs them into a `uint`.

### unpack4xI8

```swift title="Declaration"
public func unpack4xI8() -> Node
```

Unpacks a `uint` into four sign-extended signed 8-bit components.

### unpack4xU8

```swift title="Declaration"
public func unpack4xU8() -> Node
```

Unpacks a `uint` into four zero-extended unsigned 8-bit components.

### packSnorm2x16

```swift title="Declaration"
public func packSnorm2x16() -> PackFloatNode
```

Packs a normalized signed 2-component vector into 16-bit components.

### unpackSnorm2x16

```swift title="Declaration"
public func unpackSnorm2x16() -> UnpackFloatNode
```

Unpacks normalized signed 16-bit components into a 2-component vector.

### packUnorm2x16

```swift title="Declaration"
public func packUnorm2x16() -> PackFloatNode
```

Packs a normalized unsigned 2-component vector into 16-bit components.

### unpackUnorm2x16

```swift title="Declaration"
public func unpackUnorm2x16() -> UnpackFloatNode
```

Unpacks normalized unsigned 16-bit components into a 2-component vector.

### packHalf2x16

```swift title="Declaration"
public func packHalf2x16() -> PackFloatNode
```

Packs a 2-component vector into half-precision components.

### unpackHalf2x16

```swift title="Declaration"
public func unpackHalf2x16() -> UnpackFloatNode
```

Unpacks half-precision components into a 2-component vector.

### packSnorm4x8

```swift title="Declaration"
public func packSnorm4x8() -> PackFloatNode
```

Packs a normalized signed 4-component vector into 8-bit components.

### unpackSnorm4x8

```swift title="Declaration"
public func unpackSnorm4x8() -> UnpackFloatNode
```

Unpacks normalized signed 8-bit components into a 4-component vector.

### packUnorm4x8

```swift title="Declaration"
public func packUnorm4x8() -> PackFloatNode
```

Packs a normalized unsigned 4-component vector into 8-bit components.

### unpackUnorm4x8

```swift title="Declaration"
public func unpackUnorm4x8() -> UnpackFloatNode
```

Unpacks normalized unsigned 8-bit components into a 4-component vector.

### packNormalToRGB

```swift title="Declaration"
public func packNormalToRGB() -> Node
```

Packs a normal vector into a color value.

### unpackRGBToNormal

```swift title="Declaration"
public func unpackRGBToNormal() -> Node
```

Unpacks a color value into a normal vector.

### unpackNormal

```swift title="Declaration"
public func unpackNormal() -> Node
```

Unpacks a tangent-space normal from its X and Y components.

### hash

```swift title="Declaration"
public func hash() -> Node
```

Generates a hash value in the range `[0, 1]` from a seed.

### premultiplyAlpha

```swift title="Declaration"
public func premultiplyAlpha() -> Node
```

Scales the RGB channels of a color by its alpha channel.

### unpremultiplyAlpha

```swift title="Declaration"
public func unpremultiplyAlpha() -> Node
```

Divides the RGB channels of a color by its alpha channel.

### rotateUV

```swift title="Declaration"
public func rotateUV(_ rotation: Node, _ center: Node? = nil) -> Node
```

Rotates UV coordinates around a center point in radians.

### spherizeUV

```swift title="Declaration"
public func spherizeUV(_ strength: Node, _ center: Node? = nil) -> Node
```

Applies a spherical warp to UV coordinates.

### checker

```swift title="Declaration"
public func checker() -> Node
```

Creates a 2x2 checkerboard pattern from this UV coordinate node.

### equirectUV

```swift title="Declaration"
public func equirectUV() -> Node
```

Computes equirectangular UV coordinates from this direction vector node.

### equirectDirection

```swift title="Declaration"
public func equirectDirection() -> Node
```

Computes a direction vector from this equirectangular UV coordinate node.

### spritesheetUV

```swift title="Declaration"
public func spritesheetUV(_ uvNode: Node? = nil, _ frameNode: Node? = nil) -> Node
```

Computes texture coordinates for an animated sprite sheet.

### interleavedGradientNoise

```swift title="Declaration"
public func interleavedGradientNoise() -> Node
```

Computes interleaved gradient noise from a 2D position.

### vogelDiskSample

```swift title="Declaration"
public func vogelDiskSample(_ samplesCount: Node, _ phi: Node) -> Node
```

Returns a Vogel disk sample point for a sample index and rotation angle.

### getScreenPosition

```swift title="Declaration"
public func getScreenPosition(_ projectionMatrix: Node) -> Node
```

Computes a screen-space UV position from a view-space position.

### getScreenPositionFromClip

```swift title="Declaration"
public func getScreenPositionFromClip() -> Node
```

Converts a clip-space position into a screen-space UV position.

### linearToneMapping

```swift title="Declaration"
public func linearToneMapping(_ exposure: Node) -> Node
```

Applies linear tone mapping with exposure.

```js
const color = linearToneMapping( vec3( 0.25 ), float( 2 ) );
```

```swift
let color = linearToneMapping(vec3(0.25, 0.25, 0.25), float(2))
```

### reinhardToneMapping

```swift title="Declaration"
public func reinhardToneMapping(_ exposure: Node) -> Node
```

Applies Reinhard tone mapping with exposure.

```js
const color = reinhardToneMapping( vec3( 3 ), float( 1 ) );
```

```swift
let color = reinhardToneMapping(vec3(3, 3, 3), float(1))
```

### cineonToneMapping

```swift title="Declaration"
public func cineonToneMapping(_ exposure: Node) -> Node
```

Applies Cineon tone mapping with exposure.

```js
const color = cineonToneMapping( vec3( 0.204 ), float( 1 ) );
```

```swift
let color = cineonToneMapping(vec3(0.204, 0.204, 0.204), float(1))
```

### acesFilmicToneMapping

```swift title="Declaration"
public func acesFilmicToneMapping(_ exposure: Node) -> Node
```

Applies ACES filmic tone mapping with exposure.

```js
const color = acesFilmicToneMapping( vec3( 0.18 ), float( 1 ) );
```

```swift
let color = acesFilmicToneMapping(vec3(0.18, 0.18, 0.18), float(1))
```

### agxToneMapping

```swift title="Declaration"
public func agxToneMapping(_ exposure: Node) -> Node
```

Applies AgX tone mapping with exposure.

```js
const color = agxToneMapping( vec3( 0.18 ), float( 1 ) );
```

```swift
let color = agxToneMapping(vec3(0.18, 0.18, 0.18), float(1))
```

### neutralToneMapping

```swift title="Declaration"
public func neutralToneMapping(_ exposure: Node) -> Node
```

Applies neutral tone mapping with exposure.

```js
const color = neutralToneMapping( vec3( 0.1, 0.2, 0.3 ), float( 1 ) );
```

```swift
let color = neutralToneMapping(vec3(0.1, 0.2, 0.3), float(1))
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

