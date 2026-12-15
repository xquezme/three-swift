import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeTextures

// MARK: - Converters and constructors

/// Converts a value or node to a float node.
@MainActor
public func float(_ value: Float) -> ConstNode {
    ConstNode(value, nodeType: "float")
}

/// Converts a value or node to a float node.
@MainActor
public func float(_ value: Double) -> ConstNode {
    ConstNode(Float(value), nodeType: "float")
}

/// Converts a value or node to a float node.
@MainActor
public func float(_ value: Int) -> ConstNode {
    ConstNode(Float(value), nodeType: "float")
}

/// Converts a node to float.
@MainActor
public func float(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "float")
}

/// Returns a zero float node.
@MainActor
public func float() -> ConstNode {
    ConstNode(Float(0), nodeType: "float")
}

/// Converts a value or node to an int node.
@MainActor
public func int(_ value: Int) -> ConstNode {
    ConstNode(value, nodeType: "int")
}

/// Converts a node to int.
@MainActor
public func int(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "int")
}

/// Returns a zero int node.
@MainActor
public func int() -> ConstNode {
    ConstNode(0, nodeType: "int")
}

/// Converts a value or node to an unsigned int node.
@MainActor
public func uint(_ value: UInt) -> ConstNode {
    ConstNode(value, nodeType: "uint")
}

/// Converts a value to an unsigned int node.
@MainActor
public func uint(_ value: Int) -> ConstNode {
    ConstNode(UInt(max(0, value)), nodeType: "uint")
}

/// Converts a node to unsigned int.
@MainActor
public func uint(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "uint")
}

/// Returns a zero unsigned int node.
@MainActor
public func uint() -> ConstNode {
    ConstNode(UInt(0), nodeType: "uint")
}

/// Returns a boolean node.
@MainActor
public func bool(_ value: Bool) -> ConstNode {
    ConstNode(value, nodeType: "bool")
}

/// Converts a node to boolean.
@MainActor
public func bool(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "bool")
}

/// Returns a false boolean node.
@MainActor
public func bool() -> ConstNode {
    ConstNode(false, nodeType: "bool")
}

/// Creates a vec2 node from a value.
@MainActor
public func vec2(_ value: Vector2) -> Vector2Node {
    Vector2Node(value)
}

/// Creates a vec2 node from scalar components.
@MainActor
public func vec2(_ x: Float, _ y: Float) -> Vector2Node {
    Vector2Node(Vector2(x, y))
}

/// Creates a vec2 node from component nodes.
@MainActor
public func vec2(_ x: Node, _ y: Node) -> Vector2Node {
    Vector2Node([x, y])
}

/// Creates a vec2 node from a node and a scalar component.
@MainActor
public func vec2(_ x: Node, _ y: Float) -> Vector2Node {
    Vector2Node([x, float(y)])
}

/// Creates a vec2 node from a scalar and a node component.
@MainActor
public func vec2(_ x: Float, _ y: Node) -> Vector2Node {
    Vector2Node([float(x), y])
}

/// Broadcasts a scalar node to vec2.
@MainActor
public func vec2(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "vec2")
}

/// Returns a zero vec2 node.
@MainActor
public func vec2() -> Vector2Node {
    Vector2Node(Vector2(0, 0))
}

/// Creates a vec3 node from a value.
@MainActor
public func vec3(_ value: Vector3) -> Vector3Node {
    Vector3Node(value)
}

/// Creates a vec3 node from scalar components.
@MainActor
public func vec3(_ x: Float, _ y: Float, _ z: Float) -> Vector3Node {
    Vector3Node(Vector3(x, y, z))
}

/// Creates a vec3 node from component nodes.
@MainActor
public func vec3(_ x: Node, _ y: Node, _ z: Node) -> Vector3Node {
    Vector3Node([x, y, z])
}

/// Creates a vec3 node from two nodes and a scalar.
@MainActor
public func vec3(_ x: Node, _ y: Node, _ z: Float) -> Vector3Node {
    Vector3Node([x, y, float(z)])
}

/// Creates a vec3 node from a node, a scalar, and a node.
@MainActor
public func vec3(_ x: Node, _ y: Float, _ z: Node) -> Vector3Node {
    Vector3Node([x, float(y), z])
}

/// Creates a vec3 node from a scalar, a node, and a node.
@MainActor
public func vec3(_ x: Float, _ y: Node, _ z: Node) -> Vector3Node {
    Vector3Node([float(x), y, z])
}

/// Creates a vec3 node from a node, two scalars.
@MainActor
public func vec3(_ x: Node, _ y: Float, _ z: Float) -> Vector3Node {
    Vector3Node([x, float(y), float(z)])
}

/// Creates a vec3 node from a scalar, a node, and a scalar.
@MainActor
public func vec3(_ x: Float, _ y: Node, _ z: Float) -> Vector3Node {
    Vector3Node([float(x), y, float(z)])
}

/// Creates a vec3 node from two scalars and a node.
@MainActor
public func vec3(_ x: Float, _ y: Float, _ z: Node) -> Vector3Node {
    Vector3Node([float(x), float(y), z])
}

/// Broadcasts a scalar node to vec3.
@MainActor
public func vec3(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "vec3")
}

/// Returns a zero vec3 node.
@MainActor
public func vec3() -> Vector3Node {
    Vector3Node(Vector3(0, 0, 0))
}

/// Creates a vec4 node from a value.
@MainActor
public func vec4(_ value: Vector4) -> Vector4Node {
    Vector4Node(value)
}

/// Creates a vec4 node from a color.
@MainActor
public func vec4(_ color: Color, _ alpha: Float = 1) -> Vector4Node {
    Vector4Node(Vector4(color.r, color.g, color.b, alpha))
}

/// Creates a vec4 node from scalar components.
@MainActor
public func vec4(_ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Vector4Node {
    Vector4Node(Vector4(x, y, z, w))
}

/// Creates a vec4 node from component nodes.
@MainActor
public func vec4(_ x: Node, _ y: Node, _ z: Node, _ w: Node) -> Vector4Node {
    Vector4Node([x, y, z, w])
}

/// Creates a vec4 node from a vec3 node and a scalar alpha.
@MainActor
public func vec4(_ xyz: Node, _ w: Float) -> Vector4Node {
    Vector4Node([xyz, float(w)])
}

/// Creates a vec4 node from a vec3 node and an alpha node.
@MainActor
public func vec4(_ xyz: Node, _ w: Node) -> Vector4Node {
    Vector4Node([xyz, w])
}

/// Broadcasts a scalar node to vec4.
@MainActor
public func vec4(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "vec4")
}

/// Returns a zero vec4 node.
@MainActor
public func vec4() -> Vector4Node {
    Vector4Node(Vector4(0, 0, 0, 0))
}

/// Creates an ivec2 node from integer components.
@MainActor
public func ivec2(_ x: Int, _ y: Int) -> Node {
    ConvertNode(vec2(Float(x), Float(y)), convertTo: "ivec2")
}

/// Creates an ivec3 node from integer components.
@MainActor
public func ivec3(_ x: Int, _ y: Int, _ z: Int) -> Node {
    ConvertNode(vec3(Float(x), Float(y), Float(z)), convertTo: "ivec3")
}

/// Creates an ivec4 node from integer components.
@MainActor
public func ivec4(_ x: Int, _ y: Int, _ z: Int, _ w: Int) -> Node {
    ConvertNode(vec4(Float(x), Float(y), Float(z), Float(w)), convertTo: "ivec4")
}

/// Creates a uvec2 node from unsigned components.
@MainActor
public func uvec2(_ x: UInt, _ y: UInt) -> Node {
    ConvertNode(vec2(Float(x), Float(y)), convertTo: "uvec2")
}

/// Creates a uvec3 node from unsigned components.
@MainActor
public func uvec3(_ x: UInt, _ y: UInt, _ z: UInt) -> Node {
    ConvertNode(vec3(Float(x), Float(y), Float(z)), convertTo: "uvec3")
}

/// Creates a uvec4 node from unsigned components.
@MainActor
public func uvec4(_ x: UInt, _ y: UInt, _ z: UInt, _ w: UInt) -> Node {
    ConvertNode(vec4(Float(x), Float(y), Float(z), Float(w)), convertTo: "uvec4")
}

/// Creates a mat2 node from a matrix value.
@MainActor
public func mat2(_ value: Matrix2) -> ConstNode {
    ConstNode(value, nodeType: "mat2")
}

/// Creates a mat3 node from a matrix value.
@MainActor
public func mat3(_ value: Matrix3) -> Matrix3Node {
    Matrix3Node(value)
}

/// Creates a mat3 node from a node.
@MainActor
public func mat3(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "mat3")
}

/// Returns an identity mat3 node.
@MainActor
public func mat3() -> Matrix3Node {
    Matrix3Node(Matrix3())
}

/// Creates a mat4 node from a matrix value.
@MainActor
public func mat4(_ value: Matrix4) -> Matrix4Node {
    Matrix4Node(value)
}

/// Creates a mat4 node from a node.
@MainActor
public func mat4(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "mat4")
}

/// Returns an identity mat4 node.
@MainActor
public func mat4() -> Matrix4Node {
    Matrix4Node(Matrix4())
}

/// Creates a color node from a hexadecimal sRGB color.
@MainActor
public func color(_ hex: Int) -> ColorNode {
    ColorNode(hex)
}

/// Creates a color node from a color value.
@MainActor
public func color(_ value: Color) -> ColorNode {
    ColorNode(value)
}

/// Creates a color node from linear RGB components.
@MainActor
public func color(_ r: Float, _ g: Float, _ b: Float) -> ColorNode {
    ColorNode(r: r, g: g, b: b)
}

/// Converts a node to color.
@MainActor
public func color(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "color")
}

// MARK: - Uniforms, attributes, accessors

/// Creates a uniform node backed by a Swift value.
@MainActor
public func uniform(_ value: Any, _ nodeType: String? = nil) -> Node {
    if let texture = value as? Texture, nodeType == nil {
        return TextureNode(texture)
    }
    return UniformNode(value, nodeType: nodeType)
}

/// Creates a vertex attribute node.
@MainActor
public func attribute(_ name: String, _ nodeType: String? = nil) -> AttributeNode {
    AttributeNode(name, nodeType: nodeType)
}

/// Creates a UV node for a channel.
@MainActor
public func uv(_ index: Int = 0) -> UVNode {
    UVNode(index)
}

/// Creates a node for the local-space vertex position.
@MainActor
public func positionLocal() -> PositionNode { PositionNode(.local) }

/// Creates a node for the geometry position attribute.
@MainActor
public func positionGeometry() -> PositionNode { PositionNode(.geometry) }

/// Creates a node for the world-space vertex position.
@MainActor
public func positionWorld() -> PositionNode { PositionNode(.world) }

/// Creates a node for the view-space vertex position.
@MainActor
public func positionView() -> PositionNode { PositionNode(.view) }

/// Creates a node for the normalized world-space position direction.
@MainActor
public func positionWorldDirection() -> PositionNode { PositionNode(.worldDirection) }

/// Creates a node for the normalized view-space position direction.
@MainActor
public func positionViewDirection() -> PositionNode { PositionNode(.viewDirection) }

/// Creates a node for the geometry normal attribute.
@MainActor
public func normalGeometry() -> NormalNode { NormalNode(.geometry) }

/// Creates a node for the local-space normal.
@MainActor
public func normalLocal() -> NormalNode { NormalNode(.local) }

/// Creates a node for the view-space normal.
@MainActor
public func normalView() -> NormalNode { NormalNode(.view) }

/// Creates a node for the world-space normal.
@MainActor
public func normalWorld() -> NormalNode { NormalNode(.world) }

/// Creates a node for the flat view-space normal derived from derivatives.
@MainActor
public func normalFlat() -> Node {
    positionView().dFdx().cross(positionView().dFdy()).normalize()
}

/// Creates a node that reports whether the fragment is front-facing.
@MainActor
public func frontFacing() -> FrontFacingNode {
    FrontFacingNode()
}

/// Creates a node for the camera world position.
@MainActor
public func cameraPosition() -> CameraNode { CameraNode(.position) }

/// Creates a node for the camera view matrix.
@MainActor
public func cameraViewMatrix() -> CameraNode { CameraNode(.viewMatrix) }

/// Creates a node for the camera projection matrix.
@MainActor
public func cameraProjectionMatrix() -> CameraNode { CameraNode(.projectionMatrix) }

/// Creates a node for the camera normal matrix.
@MainActor
public func cameraNormalMatrix() -> CameraNode { CameraNode(.normalMatrix) }

/// Creates a node for the model world matrix.
@MainActor
public func modelWorldMatrix() -> ModelNode { ModelNode(.worldMatrix) }

/// Creates a node for the model view matrix.
@MainActor
public func modelViewMatrix() -> ModelNode { ModelNode(.viewMatrix) }

/// Creates a node for the model normal matrix.
@MainActor
public func modelNormalMatrix() -> ModelNode { ModelNode(.normalMatrix) }

/// Creates a node for the model world position.
@MainActor
public func modelPosition() -> ModelNode { ModelNode(.position) }

/// Creates a node for the model direction.
@MainActor
public func modelDirection() -> ModelNode { ModelNode(.direction) }

/// Creates a node for the model scale.
@MainActor
public func modelScale() -> ModelNode { ModelNode(.scale) }

/// Creates a node for the model view position.
@MainActor
public func modelViewPosition() -> ModelNode { ModelNode(.viewPosition) }

/// Creates a node for the projection matrix.
@MainActor
public func projectionMatrix() -> CameraNode { CameraNode(.projectionMatrix) }

/// Creates a node for the view matrix.
@MainActor
public func viewMatrix() -> CameraNode { CameraNode(.viewMatrix) }

/// Creates a texture node sampling a texture with optional coordinates.
@MainActor
public func texture(_ texture: Texture, _ uvNode: Node? = nil) -> TextureNode {
    TextureNode(texture, uvNode: uvNode)
}

/// Creates a texture node without a texture value; assign one before rendering.
@MainActor
public func texture(_ uvNode: Node) -> TextureNode {
    TextureNode(nil, uvNode: uvNode)
}

/// Creates a sampler node for a texture.
@MainActor
public func sampler(_ texture: Texture) -> TextureNode {
    TextureNode(texture)
}

/// Returns a sampler node for an existing texture node.
@MainActor
public func sampler(_ node: TextureNode) -> TextureNode {
    node
}

/// Creates a varying node.
@MainActor
public func varying(_ node: Node, _ name: String = "") -> VaryingNode {
    VaryingNode(node, name: name)
}

/// Creates a property node.
@MainActor
public func property(_ type: String, _ name: String, _ placeholderNode: Node? = nil) -> PropertyNode {
    PropertyNode(nodeType: type, name: name, placeholderNode: placeholderNode)
}

/// Creates a varying property node.
@MainActor
public func varyingProperty(_ type: String, _ name: String, _ placeholderNode: Node? = nil) -> PropertyNode {
    PropertyNode(nodeType: type, name: name, varying: true, placeholderNode: placeholderNode)
}

/// Creates a structure type node.
@MainActor
public func structType(_ layout: [StructType.StructMember], _ name: String? = nil) -> StructTypeNode {
    StructTypeNode(layout, name: name)
}

/// Builds a structure value node.
@MainActor
public func structValue(_ type: StructTypeNode, _ values: [String: Node]) -> StructNode {
    StructNode(type, values: values)
}

/// Creates an output struct node.
@MainActor
public func outputStruct(_ members: Node...) -> OutputStructNode {
    OutputStructNode(members)
}

/// Creates a split node extracting vector components.
@MainActor
public func split(_ node: Node, _ components: String) -> SplitNode {
    SplitNode(node, components: components)
}

/// Converts a node to another type.
@MainActor
public func convert(_ node: Node, _ types: String) -> ConvertNode {
    ConvertNode(node, convertTo: types)
}

/// Adds a node to the evaluation graph for its side effects and returns it.
@MainActor
public func stack(_ node: Node) -> Node {
    node
}

/// Discards the current fragment.
@MainActor
public func discard() -> DiscardNode {
    DiscardNode()
}

// MARK: - Conditions, loops, and functions

/// Selects between two nodes based on a condition.
@MainActor
public func select(_ condition: Node, _ ifNode: Node, _ elseNode: Node? = nil) -> ConditionalNode {
    ConditionalNode(condition, ifNode, elseNode)
}

/// Selects between two nodes based on a condition.
@MainActor
public func cond(_ condition: Node, _ ifNode: Node, _ elseNode: Node? = nil) -> ConditionalNode {
    ConditionalNode(condition, ifNode, elseNode)
}

/// Creates an if statement node.
@MainActor
public func If(
    _ condition: Node,
    _ body: @escaping @MainActor (NodeBuilder) -> Void
) -> IfNode {
    IfNode(condition, body)
}

/// Creates an if statement node with an else block.
@MainActor
public func If(
    _ condition: Node,
    _ body: @escaping @MainActor (NodeBuilder) -> Void,
    else elseBody: @escaping @MainActor (NodeBuilder) -> Void
) -> IfNode {
    IfNode(condition, body, else: elseBody)
}

/// Creates a count-based loop node.
@MainActor
public func Loop(
    _ count: Int,
    _ body: @escaping @MainActor (Node, NodeBuilder) -> Void
) -> LoopNode {
    LoopNode(count, body: body)
}

/// Creates a count-based loop node with a custom index name.
@MainActor
public func Loop(
    _ count: Int,
    name: String,
    _ body: @escaping @MainActor (Node, NodeBuilder) -> Void
) -> LoopNode {
    LoopNode(count, name: name, body: body)
}

/// Creates a range-based loop node.
@MainActor
public func Loop(
    start: Int,
    end: Int,
    name: String = "i",
    _ body: @escaping @MainActor (Node, NodeBuilder) -> Void
) -> LoopNode {
    LoopNode(start: start, end: end, name: name, body: body)
}

/// Creates a while-style loop node.
@MainActor
public func Loop(
    while condition: Node,
    _ body: @escaping @MainActor (NodeBuilder) -> Void
) -> LoopNode {
    LoopNode(while: condition, body: body)
}

/// Creates a node function.
@MainActor
public func Fn(
    _ name: String,
    inputs: [(String, String)],
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node
) -> FunctionNode {
    FunctionNode(name, inputs: inputs, returnType: returnType, body: body)
}

/// Creates a node function without inputs.
@MainActor
public func Fn(
    _ name: String,
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node
) -> FunctionNode {
    FunctionNode(name: name, inputs: [], returnType: returnType, bodyBuilder: body)
}

/// Creates an automatically named node function.
@MainActor
public func Fn(
    inputs: [(String, String)],
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node
) -> FunctionNode {
    let index = TSLFunctionCounter.next
    TSLFunctionCounter.next += 1
    return FunctionNode("fn\(index)", inputs: inputs, returnType: returnType, body: body)
}

/// Creates an automatically named node function without inputs.
@MainActor
public func Fn(
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node
) -> FunctionNode {
    let index = TSLFunctionCounter.next
    TSLFunctionCounter.next += 1
    return FunctionNode(name: "fn\(index)", inputs: [], returnType: returnType, bodyBuilder: body)
}

@MainActor
enum TSLFunctionCounter {
    static var next = 0
}

// MARK: - Math functions

/// Returns the absolute value.
@MainActor
public func abs(_ node: Node) -> Node { MathNode(MathNode.abs, node) }

/// Returns the sign of a value.
@MainActor
public func sign(_ node: Node) -> Node { MathNode(MathNode.sign, node) }

/// Returns the floor of a value.
@MainActor
public func floor(_ node: Node) -> Node { MathNode(MathNode.floor, node) }

/// Returns the ceiling of a value.
@MainActor
public func ceil(_ node: Node) -> Node { MathNode(MathNode.ceil, node) }

/// Returns the fractional part of a value.
@MainActor
public func fract(_ node: Node) -> Node { MathNode(MathNode.fract, node) }

/// Returns the square root.
@MainActor
public func sqrt(_ node: Node) -> Node { MathNode(MathNode.sqrt, node) }

/// Returns the inverse square root.
@MainActor
public func inverseSqrt(_ node: Node) -> Node { MathNode(MathNode.inverseSqrt, node) }

/// Returns the sine.
@MainActor
public func sin(_ node: Node) -> Node { MathNode(MathNode.sin, node) }

/// Returns the cosine.
@MainActor
public func cos(_ node: Node) -> Node { MathNode(MathNode.cos, node) }

/// Returns the tangent.
@MainActor
public func tan(_ node: Node) -> Node { MathNode(MathNode.tan, node) }

/// Returns the arc sine.
@MainActor
public func asin(_ node: Node) -> Node { MathNode(MathNode.asin, node) }

/// Returns the arc cosine.
@MainActor
public func acos(_ node: Node) -> Node { MathNode(MathNode.acos, node) }

/// Returns the arc tangent.
@MainActor
public func atan(_ node: Node) -> Node { MathNode(MathNode.atan, node) }

/// Returns the two-argument arc tangent.
@MainActor
public func atan(_ y: Node, _ x: Node) -> Node { MathNode(MathNode.atan, y, x) }

/// Returns the hyperbolic sine.
@MainActor
public func sinh(_ node: Node) -> Node { MathNode(MathNode.sinh, node) }

/// Returns the hyperbolic cosine.
@MainActor
public func cosh(_ node: Node) -> Node { MathNode(MathNode.cosh, node) }

/// Returns the hyperbolic tangent.
@MainActor
public func tanh(_ node: Node) -> Node { MathNode(MathNode.tanh, node) }

/// Returns e raised to the power of the input.
@MainActor
public func exp(_ node: Node) -> Node { MathNode(MathNode.exp, node) }

/// Returns 2 raised to the power of the input.
@MainActor
public func exp2(_ node: Node) -> Node { MathNode(MathNode.exp2, node) }

/// Returns the natural logarithm.
@MainActor
public func log(_ node: Node) -> Node { MathNode(MathNode.log, node) }

/// Returns the base-2 logarithm.
@MainActor
public func log2(_ node: Node) -> Node { MathNode(MathNode.log2, node) }

/// Returns the rounded value.
@MainActor
public func round(_ node: Node) -> Node { MathNode(MathNode.round, node) }

/// Returns the truncated value.
@MainActor
public func trunc(_ node: Node) -> Node { MathNode(MathNode.trunc, node) }

/// Returns the reciprocal.
@MainActor
public func reciprocal(_ node: Node) -> Node { MathNode(MathNode.reciprocal, node) }

/// Returns one minus the value.
@MainActor
public func oneMinus(_ node: Node) -> Node { MathNode(MathNode.oneMinus, node) }

/// Returns the negated value.
@MainActor
public func negate(_ node: Node) -> Node { MathNode(MathNode.negate, node) }

/// Converts radians to degrees.
@MainActor
public func degrees(_ node: Node) -> Node { MathNode(MathNode.degrees, node) }

/// Converts degrees to radians.
@MainActor
public func radians(_ node: Node) -> Node { MathNode(MathNode.radians, node) }

/// Normalizes a vector.
@MainActor
public func normalize(_ node: Node) -> Node { MathNode(MathNode.normalize, node) }

/// Returns the vector length.
@MainActor
public func length(_ node: Node) -> Node { MathNode(MathNode.length, node) }

/// Returns the squared vector length.
@MainActor
public func lengthSq(_ node: Node) -> Node { MathNode(MathNode.dot, node, node) }

/// Returns the distance between two points.
@MainActor
public func distance(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.distance, a, b) }

/// Returns the dot product.
@MainActor
public func dot(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.dot, a, b) }

/// Returns the cross product.
@MainActor
public func cross(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.cross, a, b) }

/// Raises a value to a power.
@MainActor
public func pow(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.pow, a, b) }

/// Raises a value to a power.
@MainActor
public func pow(_ a: Node, _ b: Float) -> Node { MathNode(MathNode.pow, a, float(b)) }

/// Returns a number raised to the power of two.
@MainActor
public func pow2(_ a: Node) -> Node { a.mul(a) }

/// Returns a number raised to the power of three.
@MainActor
public func pow3(_ a: Node) -> Node { a.mul(a).mul(a) }

/// Returns a number raised to the power of four.
@MainActor
public func pow4(_ a: Node) -> Node { let sq = a.mul(a); return sq.mul(sq) }

/// Mixes two values by a factor.
@MainActor
public func mix(_ a: Node, _ b: Node, _ t: Node) -> Node { MathNode(MathNode.mix, a, b, t) }

/// Mixes two values by a scalar factor.
@MainActor
public func mix(_ a: Node, _ b: Node, _ t: Float) -> Node { MathNode(MathNode.mix, a, b, float(t)) }

/// Clamps a value between bounds.
@MainActor
public func clamp(_ value: Node, _ low: Node, _ high: Node) -> Node {
    MathNode(MathNode.clamp, value, low, high)
}

/// Clamps a value between scalar bounds.
@MainActor
public func clamp(_ value: Node, _ low: Float, _ high: Float) -> Node {
    MathNode(MathNode.clamp, value, float(low), float(high))
}

/// Clamps a value to the unit range.
@MainActor
public func saturate(_ value: Node) -> Node {
    MathNode(MathNode.saturate, value)
}

/// Returns the lesser of two values.
@MainActor
public func min(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.min, a, b) }

/// Returns the lesser of a node and a scalar.
@MainActor
public func min(_ a: Node, _ b: Float) -> Node { MathNode(MathNode.min, a, float(b)) }

/// Returns the greater of two values.
@MainActor
public func max(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.max, a, b) }

/// Returns the greater of a node and a scalar.
@MainActor
public func max(_ a: Node, _ b: Float) -> Node { MathNode(MathNode.max, a, float(b)) }

/// Steps between two values.
@MainActor
public func step(_ edge: Node, _ x: Node) -> Node { MathNode(MathNode.step, edge, x) }

/// Steps between a scalar edge and a value.
@MainActor
public func step(_ edge: Float, _ x: Node) -> Node { MathNode(MathNode.step, float(edge), x) }

/// Returns a smooth Hermite interpolation between bounds.
@MainActor
public func smoothstep(_ low: Node, _ high: Node, _ x: Node) -> Node {
    MathNode(MathNode.smoothstep, low, high, x)
}

/// Reflects a vector about a normal.
@MainActor
public func reflect(_ incident: Node, _ normal: Node) -> Node {
    MathNode(MathNode.reflect, incident, normal)
}

/// Computes a refraction vector.
@MainActor
public func refract(_ incident: Node, _ normal: Node, _ eta: Node) -> Node {
    MathNode(MathNode.refract, incident, normal, eta)
}

/// Computes a refraction vector with a scalar ratio.
@MainActor
public func refract(_ incident: Node, _ normal: Node, _ eta: Float) -> Node {
    MathNode(MathNode.refract, incident, normal, float(eta))
}

/// Returns the absolute difference between two values.
@MainActor
public func difference(_ a: Node, _ b: Node) -> Node {
    MathNode(MathNode.difference, a, b)
}

/// Tests whether all components are true.
@MainActor
public func all(_ node: Node) -> Node { MathNode(MathNode.all, node) }

/// Tests whether any component is true.
@MainActor
public func any(_ node: Node) -> Node { MathNode(MathNode.any, node) }

/// Returns the derivative in screen x.
@MainActor
public func dFdx(_ node: Node) -> Node { MathNode(MathNode.dFdx, node) }

/// Returns the derivative in screen y.
@MainActor
public func dFdy(_ node: Node) -> Node { MathNode(MathNode.dFdy, node) }

/// Returns the derivative width.
@MainActor
public func fwidth(_ node: Node) -> Node { MathNode(MathNode.fwidth, node) }

/// Transposes a matrix.
@MainActor
public func transpose(_ node: Node) -> Node { MathNode(MathNode.transpose, node) }

/// Returns the determinant of a matrix.
@MainActor
public func determinant(_ node: Node) -> Node { MathNode(MathNode.determinant, node) }

/// Returns the inverse of a matrix.
@MainActor
public func inverse(_ node: Node) -> Node { MathNode(MathNode.inverse, node) }

/// Faces a vector toward a reference.
@MainActor
public func faceForward(_ normal: Node, _ viewDir: Node, _ ref: Node) -> Node {
    MathNode(MathNode.faceForward, normal, viewDir, ref)
}

/// Transforms a direction by a matrix.
@MainActor
public func transformDirection(_ direction: Node, _ matrix: Node) -> Node {
    MathNode(MathNode.transformDirection, direction, matrix)
}

// MARK: - Node extension: operators and methods

@MainActor
public extension Node {
    // MARK: Operators

    /// Adds another node.
    func add(_ other: Node) -> Node { OperatorNode("+", self, other) }
    /// Adds a scalar.
    func add(_ value: Float) -> Node { add(float(value)) }
    /// Subtracts another node.
    func sub(_ other: Node) -> Node { OperatorNode("-", self, other) }
    /// Subtracts a scalar.
    func sub(_ value: Float) -> Node { sub(float(value)) }
    /// Multiplies by another node.
    func mul(_ other: Node) -> Node { OperatorNode("*", self, other) }
    /// Multiplies by a scalar.
    func mul(_ value: Float) -> Node { mul(float(value)) }
    /// Divides by another node.
    func div(_ other: Node) -> Node { OperatorNode("/", self, other) }
    /// Divides by a scalar.
    func div(_ value: Float) -> Node { div(float(value)) }
    /// Computes the remainder with another node.
    func mod(_ other: Node) -> Node { OperatorNode("%", self, other) }
    /// Computes the remainder with a scalar.
    func mod(_ value: Float) -> Node { mod(float(value)) }
    /// Negates the node.
    func negate() -> Node { MathNode(MathNode.negate, self) }

    /// Tests equality.
    func equal(_ other: Node) -> Node { OperatorNode("==", self, other) }
    /// Tests equality with a scalar.
    func equal(_ value: Float) -> Node { equal(float(value)) }
    /// Tests inequality.
    func notEqual(_ other: Node) -> Node { OperatorNode("!=", self, other) }
    /// Tests inequality with a scalar.
    func notEqual(_ value: Float) -> Node { notEqual(float(value)) }
    /// Tests less-than.
    func lessThan(_ other: Node) -> Node { OperatorNode("<", self, other) }
    /// Tests less-than with a scalar.
    func lessThan(_ value: Float) -> Node { lessThan(float(value)) }
    /// Tests greater-than.
    func greaterThan(_ other: Node) -> Node { OperatorNode(">", self, other) }
    /// Tests greater-than with a scalar.
    func greaterThan(_ value: Float) -> Node { greaterThan(float(value)) }
    /// Tests less-than-or-equal.
    func lessThanEqual(_ other: Node) -> Node { OperatorNode("<=", self, other) }
    /// Tests less-than-or-equal with a scalar.
    func lessThanEqual(_ value: Float) -> Node { lessThanEqual(float(value)) }
    /// Tests greater-than-or-equal.
    func greaterThanEqual(_ other: Node) -> Node { OperatorNode(">=", self, other) }
    /// Tests greater-than-or-equal with a scalar.
    func greaterThanEqual(_ value: Float) -> Node { greaterThanEqual(float(value)) }
    /// Logical and.
    func and(_ other: Node) -> Node { OperatorNode("&&", self, other) }
    /// Logical or.
    func or(_ other: Node) -> Node { OperatorNode("||", self, other) }
    /// Logical not.
    func not() -> Node { OperatorNode("!", self) }
    /// Logical exclusive-or.
    func xor(_ other: Node) -> Node { OperatorNode("^^", self, other) }
    /// Bitwise and.
    func bitAnd(_ other: Node) -> Node { OperatorNode("&", self, other) }
    /// Bitwise or.
    func bitOr(_ other: Node) -> Node { OperatorNode("|", self, other) }
    /// Bitwise xor.
    func bitXor(_ other: Node) -> Node { OperatorNode("^", self, other) }
    /// Bitwise not.
    func bitNot() -> Node { OperatorNode("~", self) }
    /// Shifts left.
    func shiftLeft(_ other: Node) -> Node { OperatorNode("<<", self, other) }
    /// Shifts right.
    func shiftRight(_ other: Node) -> Node { OperatorNode(">>", self, other) }

    // MARK: Assignment

    /// Assigns a source node to this node.
    func assign(_ source: Node) -> AssignNode { AssignNode(self, source) }
    /// Assigns a scalar to this node.
    func assign(_ value: Float) -> AssignNode { AssignNode(self, float(value)) }
    /// Adds and assigns a node.
    func addAssign(_ other: Node) -> AssignNode { assign(add(other)) }
    /// Adds and assigns a scalar.
    func addAssign(_ value: Float) -> AssignNode { assign(add(value)) }
    /// Subtracts and assigns a node.
    func subAssign(_ other: Node) -> AssignNode { assign(sub(other)) }
    /// Subtracts and assigns a scalar.
    func subAssign(_ value: Float) -> AssignNode { assign(sub(value)) }
    /// Multiplies and assigns a node.
    func mulAssign(_ other: Node) -> AssignNode { assign(mul(other)) }
    /// Multiplies and assigns a scalar.
    func mulAssign(_ value: Float) -> AssignNode { assign(mul(value)) }
    /// Divides and assigns a node.
    func divAssign(_ other: Node) -> AssignNode { assign(div(other)) }
    /// Divides and assigns a scalar.
    func divAssign(_ value: Float) -> AssignNode { assign(div(value)) }
    /// Modulo and assign.
    func modAssign(_ other: Node) -> AssignNode { assign(mod(other)) }
    /// Modulo and assign.
    func modAssign(_ value: Float) -> AssignNode { assign(mod(value)) }

    // MARK: Math methods

    /// Returns the absolute value.
    func abs() -> Node { MathNode(MathNode.abs, self) }
    /// Returns the sign.
    func sign() -> Node { MathNode(MathNode.sign, self) }
    /// Returns the floor.
    func floor() -> Node { MathNode(MathNode.floor, self) }
    /// Returns the ceiling.
    func ceil() -> Node { MathNode(MathNode.ceil, self) }
    /// Returns the fractional part.
    func fract() -> Node { MathNode(MathNode.fract, self) }
    /// Returns the square root.
    func sqrt() -> Node { MathNode(MathNode.sqrt, self) }
    /// Returns the inverse square root.
    func inverseSqrt() -> Node { MathNode(MathNode.inverseSqrt, self) }
    /// Returns the sine.
    func sin() -> Node { MathNode(MathNode.sin, self) }
    /// Returns the cosine.
    func cos() -> Node { MathNode(MathNode.cos, self) }
    /// Returns the tangent.
    func tan() -> Node { MathNode(MathNode.tan, self) }
    /// Returns the arc sine.
    func asin() -> Node { MathNode(MathNode.asin, self) }
    /// Returns the arc cosine.
    func acos() -> Node { MathNode(MathNode.acos, self) }
    /// Returns the arc tangent.
    func atan() -> Node { MathNode(MathNode.atan, self) }
    /// Returns the two-argument arc tangent.
    func atan(_ other: Node) -> Node { MathNode(MathNode.atan, self, other) }
    /// Returns the hyperbolic sine.
    func sinh() -> Node { MathNode(MathNode.sinh, self) }
    /// Returns the hyperbolic cosine.
    func cosh() -> Node { MathNode(MathNode.cosh, self) }
    /// Returns the hyperbolic tangent.
    func tanh() -> Node { MathNode(MathNode.tanh, self) }
    /// Returns e raised to the input power.
    func exp() -> Node { MathNode(MathNode.exp, self) }
    /// Returns 2 raised to the input power.
    func exp2() -> Node { MathNode(MathNode.exp2, self) }
    /// Returns the natural logarithm.
    func log() -> Node { MathNode(MathNode.log, self) }
    /// Returns the base-2 logarithm.
    func log2() -> Node { MathNode(MathNode.log2, self) }
    /// Returns the rounded value.
    func round() -> Node { MathNode(MathNode.round, self) }
    /// Returns the truncated value.
    func trunc() -> Node { MathNode(MathNode.trunc, self) }
    /// Returns the reciprocal.
    func reciprocal() -> Node { MathNode(MathNode.reciprocal, self) }
    /// Returns one minus the value.
    func oneMinus() -> Node { MathNode(MathNode.oneMinus, self) }
    /// Returns the degrees value.
    func degrees() -> Node { MathNode(MathNode.degrees, self) }
    /// Returns the radians value.
    func radians() -> Node { MathNode(MathNode.radians, self) }
    /// Normalizes the node.
    func normalize() -> Node { MathNode(MathNode.normalize, self) }
    /// Returns the length.
    func length() -> Node { MathNode(MathNode.length, self) }
    /// Returns the squared length.
    func lengthSq() -> Node { dot(self) }
    /// Returns the distance to another node.
    func distance(_ other: Node) -> Node { MathNode(MathNode.distance, self, other) }
    /// Returns the dot product.
    func dot(_ other: Node) -> Node { MathNode(MathNode.dot, self, other) }
    /// Returns the cross product.
    func cross(_ other: Node) -> Node { MathNode(MathNode.cross, self, other) }
    /// Raises to a power.
    func pow(_ other: Node) -> Node { MathNode(MathNode.pow, self, other) }
    /// Raises to a scalar power.
    func pow(_ value: Float) -> Node { MathNode(MathNode.pow, self, float(value)) }
    /// Mixes with another node by a factor.
    func mix(_ other: Node, _ t: Node) -> Node { MathNode(MathNode.mix, self, other, t) }
    /// Mixes with another node by a scalar factor.
    func mix(_ other: Node, _ t: Float) -> Node { MathNode(MathNode.mix, self, other, float(t)) }
    /// Clamps between two nodes.
    func clamp(_ low: Node, _ high: Node) -> Node { MathNode(MathNode.clamp, self, low, high) }
    /// Clamps between scalar bounds.
    func clamp(_ low: Float, _ high: Float) -> Node { MathNode(MathNode.clamp, self, float(low), float(high)) }
    /// Clamps to the unit range.
    func saturate() -> Node { MathNode(MathNode.saturate, self) }
    /// Returns the minimum with another node.
    func min(_ other: Node) -> Node { MathNode(MathNode.min, self, other) }
    /// Returns the minimum with a scalar.
    func min(_ value: Float) -> Node { MathNode(MathNode.min, self, float(value)) }
    /// Returns the maximum with another node.
    func max(_ other: Node) -> Node { MathNode(MathNode.max, self, other) }
    /// Returns the maximum with a scalar.
    func max(_ value: Float) -> Node { MathNode(MathNode.max, self, float(value)) }
    /// Steps by an edge.
    func step(_ edge: Node) -> Node { MathNode(MathNode.step, edge, self) }
    /// Steps by a scalar edge.
    func step(_ edge: Float) -> Node { MathNode(MathNode.step, float(edge), self) }
    /// Smooth-steps between bounds.
    func smoothstep(_ low: Node, _ high: Node) -> Node { MathNode(MathNode.smoothstep, low, high, self) }
    /// Reflects about a normal.
    func reflect(_ normal: Node) -> Node { MathNode(MathNode.reflect, self, normal) }
    /// Refracts through a normal.
    func refract(_ normal: Node, _ eta: Node) -> Node { MathNode(MathNode.refract, self, normal, eta) }
    /// Returns the absolute difference to another node.
    func difference(_ other: Node) -> Node { MathNode(MathNode.difference, self, other) }
    /// Tests whether all components are true.
    func all() -> Node { MathNode(MathNode.all, self) }
    /// Tests whether any component is true.
    func any() -> Node { MathNode(MathNode.any, self) }
    /// Returns the screen-space x derivative.
    func dFdx() -> Node { MathNode(MathNode.dFdx, self) }
    /// Returns the screen-space y derivative.
    func dFdy() -> Node { MathNode(MathNode.dFdy, self) }
    /// Returns the derivative width.
    func fwidth() -> Node { MathNode(MathNode.fwidth, self) }
    /// Transposes a matrix.
    func transpose() -> Node { MathNode(MathNode.transpose, self) }
    /// Returns the matrix determinant.
    func determinant() -> Node { MathNode(MathNode.determinant, self) }
    /// Returns the matrix inverse.
    func inverse() -> Node { MathNode(MathNode.inverse, self) }
    /// Faces a direction.
    func faceForward(_ viewDir: Node, _ ref: Node) -> Node {
        MathNode(MathNode.faceForward, self, viewDir, ref)
    }
    /// Transforms a direction by a matrix.
    func transformDirection(_ matrix: Node) -> Node {
        MathNode(MathNode.transformDirection, self, matrix)
    }

    // MARK: Type conversions

    /// Converts to float.
    func toFloat() -> Node { ConvertNode(self, convertTo: "float") }
    /// Converts to int.
    func toInt() -> Node { ConvertNode(self, convertTo: "int") }
    /// Converts to unsigned int.
    func toUint() -> Node { ConvertNode(self, convertTo: "uint") }
    /// Converts to bool.
    func toBool() -> Node { ConvertNode(self, convertTo: "bool") }
    /// Converts to vec2.
    func toVec2() -> Node { ConvertNode(self, convertTo: "vec2") }
    /// Converts to vec3.
    func toVec3() -> Node { ConvertNode(self, convertTo: "vec3") }
    /// Converts to vec4.
    func toVec4() -> Node { ConvertNode(self, convertTo: "vec4") }
    /// Converts to color.
    func toColor() -> Node { ConvertNode(self, convertTo: "color") }

    // MARK: Variables and selections

    /// Declares a mutable variable holding this node.
    func toVar(_ name: String? = nil) -> VarNode {
        VarNode(self, name: name, readOnly: false)
    }
    /// Declares a read-only variable holding this node.
    func toConst(_ name: String? = nil) -> VarNode {
        VarNode(self, name: name, readOnly: true)
    }
    /// Interpolates this node between stages.
    func toVarying(_ name: String = "") -> VaryingNode {
        VaryingNode(self, name: name)
    }
    /// Selects this value when the current node condition is true.
    func select(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode {
        ConditionalNode(self, ifTrue, elseNode)
    }
    /// Alias for `select`.
    func cond(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode {
        ConditionalNode(self, ifTrue, elseNode)
    }
    /// Extracts a swizzle from this node.
    func split(_ components: String) -> SplitNode {
        SplitNode(self, components: components)
    }
    /// Returns a member node for a structure member name.
    func get(_ member: String) -> MemberNode {
        MemberNode(self, member)
    }

    /// The x component.
    var x: Node { SplitNode(self, components: "x") }
    /// The y component.
    var y: Node { SplitNode(self, components: "y") }
    /// The z component.
    var z: Node { SplitNode(self, components: "z") }
    /// The w component.
    var w: Node { SplitNode(self, components: "w") }
    /// The red component.
    var r: Node { SplitNode(self, components: "x") }
    /// The green component.
    var g: Node { SplitNode(self, components: "y") }
    /// The blue component.
    var b: Node { SplitNode(self, components: "z") }
    /// The alpha component.
    var a: Node { SplitNode(self, components: "w") }
    /// The xy swizzle.
    var xy: Node { SplitNode(self, components: "xy") }
    /// The xz swizzle.
    var xz: Node { SplitNode(self, components: "xz") }
    /// The yz swizzle.
    var yz: Node { SplitNode(self, components: "yz") }
    /// The xyz swizzle.
    var xyz: Node { SplitNode(self, components: "xyz") }
    /// The rgb swizzle.
    var rgb: Node { SplitNode(self, components: "xyz") }
    /// The rgba swizzle.
    var rgba: Node { SplitNode(self, components: "xyzw") }
    /// The st swizzle.
    var st: Node { SplitNode(self, components: "xy") }
}

/// Named TSL constants.
@MainActor
public enum TSL {
    /// The float constant pi.
    public static let PI = ConstNode(Float.pi, nodeType: "float")
    /// The float constant two pi.
    public static let TWO_PI = ConstNode(Float.pi * 2, nodeType: "float")
    /// The float constant half pi.
    public static let HALF_PI = ConstNode(Float.pi * 0.5, nodeType: "float")
    /// The float epsilon constant.
    public static let EPSILON = ConstNode(Float(1e-6), nodeType: "float")
    /// The float infinity constant.
    public static let INFINITY = ConstNode(Float(1e6), nodeType: "float")
}
