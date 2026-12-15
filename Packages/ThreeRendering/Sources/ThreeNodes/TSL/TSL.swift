import CoreGraphics
import Foundation
import Synchronization
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures
extension ConstNode {
    /// Creates a float constant node.
    public convenience init(float value: Float) {
        self.init(value, nodeType: "float")
        assignable = true
    }

    /// Creates an integer constant node.
    public convenience init(int value: Int) {
        self.init(value, nodeType: "int")
        assignable = true
    }

    /// Creates an unsigned integer constant node.
    public convenience init(uint value: UInt) {
        self.init(value, nodeType: "uint")
        assignable = true
    }

    /// Creates an unsigned integer constant node from a signed integer.
    public convenience init(uint value: Int) {
        self.init(UInt(Swift.max(0, value)), nodeType: "uint")
        assignable = true
    }

    /// Creates a boolean constant node.
    public convenience init(bool value: Bool) {
        self.init(value, nodeType: "bool")
        assignable = true
    }
}

/// A node holding a two-by-two matrix constant.
public final class Matrix2Node: ConstNode {
    /// Creates a matrix node from a matrix value.
    public init(_ matrix: Matrix2) {
        super.init(matrix, nodeType: "mat2")
    }
}
extension Vector2Node {
    /// Creates a zero vector node.
    public convenience init() {
        self.init(Vector2(0, 0))
    }

    /// Creates a vector node from scalar components.
    public convenience init(_ x: Float, _ y: Float) {
        self.init(Vector2(x, y))
    }

    /// Creates a vector node from a scalar and a node component.
    public convenience init(_ x: Float, _ y: Node) {
        self.init([ConstNode(float: x), y])
    }
}
extension Vector3Node {
    /// Creates a zero vector node.
    public convenience init() {
        self.init(Vector3(0, 0, 0))
    }

    /// Creates a vector node from scalar components.
    public convenience init(_ x: Float, _ y: Float, _ z: Float) {
        self.init(Vector3(x, y, z))
    }

    /// Creates a vector node from two scalar components and a node.
    public convenience init(_ x: Float, _ y: Float, _ z: Node) {
        self.init([ConstNode(float: x), ConstNode(float: y), z])
    }

    /// Creates a vector node from a scalar, a node, and a scalar.
    public convenience init(_ x: Float, _ y: Node, _ z: Float) {
        self.init([ConstNode(float: x), y, ConstNode(float: z)])
    }

    /// Creates a vector node from a scalar and two nodes.
    public convenience init(_ x: Float, _ y: Node, _ z: Node) {
        self.init([ConstNode(float: x), y, z])
    }
}
extension Vector4Node {
    /// Creates a zero vector node.
    public convenience init() {
        self.init(Vector4(0, 0, 0, 0))
    }

    /// Creates a vector node from a color and an alpha value.
    public convenience init(_ color: Color, _ alpha: Float = 1) {
        self.init(Vector4(color.r, color.g, color.b, alpha))
    }

    /// Creates a vector node from scalar components.
    public convenience init(_ x: Float, _ y: Float, _ z: Float, _ w: Float) {
        self.init(Vector4(x, y, z, w))
    }
}
extension TextureNode {
    /// Returns this sampler node.
    public func sampler() -> TextureNode {
        self
    }
}
enum TSLFunctionCounter: Sendable {
    private static let state = Mutex(0)

    static func next() -> Int {
        state.withLock { value in
            let current = value
            value += 1
            return current
        }
    }
}
extension FunctionNode {
    /// Creates a node function without inputs.
    public convenience init(
        _ name: String,
        returnType: String = "float",
        body: @escaping ([Node], NodeBuilder) -> Node,
    ) {
        self.init(name: name, returnType: returnType, bodyBuilder: body)
    }

    /// Creates an automatically named node function with inputs.
    public convenience init(
        inputs: [(String, String)],
        returnType: String = "float",
        body: @escaping ([Node], NodeBuilder) -> Node,
    ) {
        let index = TSLFunctionCounter.next()
        self.init("fn\(index)", inputs: inputs, returnType: returnType, body: body)
    }

    /// Creates an automatically named node function without inputs.
    public convenience init(
        returnType: String = "float",
        body: @escaping ([Node], NodeBuilder) -> Node,
    ) {
        let index = TSLFunctionCounter.next()
        self.init(name: "fn\(index)", returnType: returnType, bodyBuilder: body)
    }
}
extension Node {
    /// Creates a uniform node backed by a Swift value.
    public static func uniform(_ value: Any, _ nodeType: String? = nil) -> Node {
        if let texture = value as? Texture, nodeType == nil {
            return TextureNode(texture)
        }
        return UniformNode(value, nodeType: nodeType)
    }

    /// Creates a node for the flat view-space normal derived from derivatives.
    public static func normalFlat() -> Node {
        PositionNode(.view).dFdx().cross(PositionNode(.view).dFdy()).normalize()
    }
}

// MARK: - Node extension: operators and methods
extension Node {
    /// Converts a node to float.
    public func float() -> Node {
        let result = ConvertNode(self, convertTo: "float")
        result.assignable = true
        return result
    }

    /// Converts a node to int.
    public func int() -> Node {
        let result = ConvertNode(self, convertTo: "int")
        result.assignable = true
        return result
    }

    /// Converts a node to unsigned int.
    public func uint() -> Node {
        let result = ConvertNode(self, convertTo: "uint")
        result.assignable = true
        return result
    }

    /// Converts a node to boolean.
    public func bool() -> Node {
        let result = ConvertNode(self, convertTo: "bool")
        result.assignable = true
        return result
    }

    /// Creates a vec2 node from component nodes.
    public func vec2(_ y: Node) -> Vector2Node {
        Vector2Node([self, y])
    }

    /// Creates a vec2 node from a node and a scalar component.
    public func vec2(_ y: Float) -> Vector2Node {
        Vector2Node([self, ConstNode(float: y)])
    }

    /// Broadcasts a scalar node to vec2.
    public func vec2() -> Node {
        ConvertNode(self, convertTo: "vec2")
    }

    /// Creates a vec3 node from component nodes.
    public func vec3(_ y: Node, _ z: Node) -> Vector3Node {
        Vector3Node([self, y, z])
    }

    /// Creates a vec3 node from two nodes and a scalar.
    public func vec3(_ y: Node, _ z: Float) -> Vector3Node {
        Vector3Node([self, y, ConstNode(float: z)])
    }

    /// Creates a vec3 node from a node, a scalar, and a node.
    public func vec3(_ y: Float, _ z: Node) -> Vector3Node {
        Vector3Node([self, ConstNode(float: y), z])
    }

    /// Creates a vec3 node from a node, two scalars.
    public func vec3(_ y: Float, _ z: Float) -> Vector3Node {
        Vector3Node([self, ConstNode(float: y), ConstNode(float: z)])
    }

    /// Broadcasts a scalar node to vec3.
    public func vec3() -> Node {
        ConvertNode(self, convertTo: "vec3")
    }

    /// Creates a vec4 node from component nodes.
    public func vec4(_ y: Node, _ z: Node, _ w: Node) -> Vector4Node {
        Vector4Node([self, y, z, w])
    }

    /// Creates a vec4 node from a vec3 node and a scalar alpha.
    public func vec4(_ w: Float) -> Vector4Node {
        Vector4Node([self, ConstNode(float: w)])
    }

    /// Creates a vec4 node from a vec3 node and an alpha node.
    public func vec4(_ w: Node) -> Vector4Node {
        Vector4Node([self, w])
    }

    /// Broadcasts a scalar node to vec4.
    public func vec4() -> Node {
        ConvertNode(self, convertTo: "vec4")
    }

    /// Broadcasts an integer node to ivec2.
    public func ivec2() -> Node {
        TypedVectorNode("ivec2", [self])
    }

    /// Broadcasts an integer node to ivec3.
    public func ivec3() -> Node {
        TypedVectorNode("ivec3", [self])
    }

    /// Broadcasts an integer node to ivec4.
    public func ivec4() -> Node {
        TypedVectorNode("ivec4", [self])
    }

    /// Creates a uvec2 node from component nodes.
    public func uvec2(_ y: Node) -> Node {
        TypedVectorNode("uvec2", [self, y])
    }

    /// Broadcasts an unsigned integer node to uvec2.
    public func uvec2() -> Node {
        TypedVectorNode("uvec2", [self])
    }

    /// Broadcasts an unsigned integer node to uvec3.
    public func uvec3() -> Node {
        TypedVectorNode("uvec3", [self])
    }

    /// Broadcasts an unsigned integer node to uvec4.
    public func uvec4() -> Node {
        TypedVectorNode("uvec4", [self])
    }

    /// Creates a bvec2 node from boolean nodes.
    public func bvec2(_ y: Node) -> Node {
        TypedVectorNode("bvec2", [self, y])
    }

    /// Broadcasts a boolean node to bvec2.
    public func bvec2() -> Node {
        TypedVectorNode("bvec2", [self])
    }

    /// Creates a bvec3 node from boolean nodes.
    public func bvec3(_ y: Node, _ z: Node) -> Node {
        TypedVectorNode("bvec3", [self, y, z])
    }

    /// Broadcasts a boolean node to bvec3.
    public func bvec3() -> Node {
        TypedVectorNode("bvec3", [self])
    }

    /// Creates a bvec4 node from boolean nodes.
    public func bvec4(_ y: Node, _ z: Node, _ w: Node) -> Node {
        TypedVectorNode("bvec4", [self, y, z, w])
    }

    /// Broadcasts a boolean node to bvec4.
    public func bvec4() -> Node {
        TypedVectorNode("bvec4", [self])
    }

    /// Creates a mat3 node from three column vector nodes.
    public func mat3(_ column1: Node, _ column2: Node) -> Node {
        MatrixConstructorNode("mat3", columns: [self, column1, column2])
    }

    /// Creates a mat3 node from a node.
    public func mat3() -> Node {
        ConvertNode(self, convertTo: "mat3")
    }

    /// Creates a mat4 node from a node.
    public func mat4() -> Node {
        ConvertNode(self, convertTo: "mat4")
    }

    /// Converts a node to color.
    public func color() -> Node {
        ConvertNode(self, convertTo: "color")
    }

    /// Creates a texture node without a texture value; assign one before rendering.
    public func texture() -> TextureNode {
        TextureNode(nil, uvNode: self)
    }

    /// Creates a varying node.
    public func varying(_ name: String = "") -> VaryingNode {
        VaryingNode(self, name: name)
    }

    /// Converts a node to another type.
    public func convert(_ types: String) -> ConvertNode {
        ConvertNode(self, convertTo: types)
    }

    /// Adds a node to the evaluation graph for its side effects and returns it.
    public func stack() -> Node {
        self
    }

    /// Returns a number raised to the power of two.
    public func pow2() -> Node { self.mul(self) }

    /// Returns a number raised to the power of three.
    public func pow3() -> Node { self.mul(self).mul(self) }

    /// Returns a number raised to the power of four.
    public func pow4() -> Node {
        let sq = self.mul(self)
        return sq.mul(sq)
    }

    /// Computes a refraction vector with a scalar ratio.
    public func refract(_ normal: Node, _ eta: Float) -> Node {
        MathNode(MathNode.refract, self, normal, ConstNode(float: eta))
    }

    /// Creates an ivec2 node from integer components.
    public static func ivec2(_ x: Int, _ y: Int) -> Node {
        TypedVectorNode("ivec2", [ConstNode(int: x), ConstNode(int: y)])
    }
    /// Broadcasts an integer scalar to ivec2.
    public static func ivec2(_ x: Int) -> Node {
        ConstNode(int: x).ivec2()
    }
    /// Creates an ivec3 node from integer components.
    public static func ivec3(_ x: Int, _ y: Int, _ z: Int) -> Node {
        TypedVectorNode("ivec3", [ConstNode(int: x), ConstNode(int: y), ConstNode(int: z)])
    }
    /// Broadcasts an integer scalar to ivec3.
    public static func ivec3(_ x: Int) -> Node {
        ConstNode(int: x).ivec3()
    }
    /// Creates an ivec4 node from integer components.
    public static func ivec4(_ x: Int, _ y: Int, _ z: Int, _ w: Int) -> Node {
        TypedVectorNode("ivec4", [ConstNode(int: x), ConstNode(int: y), ConstNode(int: z), ConstNode(int: w)])
    }
    /// Broadcasts an integer scalar to ivec4.
    public static func ivec4(_ x: Int) -> Node {
        ConstNode(int: x).ivec4()
    }
    /// Creates a uvec2 node from unsigned components.
    public static func uvec2(_ x: UInt, _ y: UInt) -> Node {
        TypedVectorNode("uvec2", [ConstNode(uint: x), ConstNode(uint: y)])
    }
    /// Broadcasts an unsigned integer scalar to uvec2.
    public static func uvec2(_ x: UInt) -> Node {
        ConstNode(uint: x).uvec2()
    }
    /// Creates a uvec3 node from unsigned components.
    public static func uvec3(_ x: UInt, _ y: UInt, _ z: UInt) -> Node {
        TypedVectorNode("uvec3", [ConstNode(uint: x), ConstNode(uint: y), ConstNode(uint: z)])
    }
    /// Broadcasts an unsigned integer scalar to uvec3.
    public static func uvec3(_ x: UInt) -> Node {
        ConstNode(uint: x).uvec3()
    }
    /// Creates a uvec4 node from unsigned components.
    public static func uvec4(_ x: UInt, _ y: UInt, _ z: UInt, _ w: UInt) -> Node {
        TypedVectorNode("uvec4", [ConstNode(uint: x), ConstNode(uint: y), ConstNode(uint: z), ConstNode(uint: w)])
    }
    /// Broadcasts an unsigned integer scalar to uvec4.
    public static func uvec4(_ x: UInt) -> Node {
        ConstNode(uint: x).uvec4()
    }
    /// Creates a bvec2 node from boolean components.
    public static func bvec2(_ x: Bool, _ y: Bool) -> Node {
        ConstNode(bool: x).bvec2(ConstNode(bool: y))
    }
    /// Broadcasts a boolean scalar to bvec2.
    public static func bvec2(_ x: Bool) -> Node {
        ConstNode(bool: x).bvec2()
    }
    /// Creates a bvec3 node from boolean components.
    public static func bvec3(_ x: Bool, _ y: Bool, _ z: Bool) -> Node {
        ConstNode(bool: x).bvec3(ConstNode(bool: y), ConstNode(bool: z))
    }
    /// Broadcasts a boolean scalar to bvec3.
    public static func bvec3(_ x: Bool) -> Node {
        ConstNode(bool: x).bvec3()
    }
    /// Creates a bvec4 node from boolean components.
    public static func bvec4(_ x: Bool, _ y: Bool, _ z: Bool, _ w: Bool) -> Node {
        ConstNode(bool: x).bvec4(ConstNode(bool: y), ConstNode(bool: z), ConstNode(bool: w))
    }
    /// Broadcasts a boolean scalar to bvec4.
    public static func bvec4(_ x: Bool) -> Node {
        ConstNode(bool: x).bvec4()
    }

    // MARK: Operators

    /// Adds another node.
    public func add(_ other: Node) -> Node { OperatorNode("+", self, other) }
    /// Adds a scalar.
    public func add(_ value: Float) -> Node { add(ConstNode(float: value)) }
    /// Subtracts another node.
    public func sub(_ other: Node) -> Node { OperatorNode("-", self, other) }
    /// Subtracts a scalar.
    public func sub(_ value: Float) -> Node { sub(ConstNode(float: value)) }
    /// Multiplies by another node.
    public func mul(_ other: Node) -> Node { OperatorNode("*", self, other) }
    /// Multiplies by a scalar.
    public func mul(_ value: Float) -> Node { OperatorNode("*", self, ConstNode(float: value)) }
    /// Divides by another node.
    public func div(_ other: Node) -> Node { OperatorNode("/", self, other) }
    /// Divides by a scalar.
    public func div(_ value: Float) -> Node { div(ConstNode(float: value)) }
    /// Computes the remainder with another node.
    public func mod(_ other: Node) -> Node { OperatorNode("%", self, other) }
    /// Computes the remainder with a scalar.
    public func mod(_ value: Float) -> Node { mod(ConstNode(float: value)) }
    /// Negates the node.
    public func negate() -> Node { MathNode(MathNode.negate, self) }

    /// Tests equality.
    public func equal(_ other: Node) -> Node { OperatorNode("==", self, other) }
    /// Tests equality with a scalar.
    public func equal(_ value: Float) -> Node { equal(ConstNode(float: value)) }
    /// Tests inequality.
    public func notEqual(_ other: Node) -> Node { OperatorNode("!=", self, other) }
    /// Tests inequality with a scalar.
    public func notEqual(_ value: Float) -> Node { notEqual(ConstNode(float: value)) }
    /// Tests less-than.
    public func lessThan(_ other: Node) -> Node { OperatorNode("<", self, other) }
    /// Tests less-than with a scalar.
    public func lessThan(_ value: Float) -> Node { lessThan(ConstNode(float: value)) }
    /// Tests greater-than.
    public func greaterThan(_ other: Node) -> Node { OperatorNode(">", self, other) }
    /// Tests greater-than with a scalar.
    public func greaterThan(_ value: Float) -> Node { greaterThan(ConstNode(float: value)) }
    /// Tests less-than-or-equal.
    public func lessThanEqual(_ other: Node) -> Node { OperatorNode("<=", self, other) }
    /// Tests less-than-or-equal with a scalar.
    public func lessThanEqual(_ value: Float) -> Node { lessThanEqual(ConstNode(float: value)) }
    /// Tests greater-than-or-equal.
    public func greaterThanEqual(_ other: Node) -> Node { OperatorNode(">=", self, other) }
    /// Tests greater-than-or-equal with a scalar.
    public func greaterThanEqual(_ value: Float) -> Node { greaterThanEqual(ConstNode(float: value)) }
    /// Logical and.
    public func and(_ other: Node) -> Node { OperatorNode("&&", self, other) }
    /// Logical or.
    public func or(_ other: Node) -> Node { OperatorNode("||", self, other) }
    /// Logical not.
    public func not() -> Node { OperatorNode("!", self) }
    /// Logical exclusive-or.
    public func xor(_ other: Node) -> Node { OperatorNode("^^", self, other) }
    /// Bitwise and.
    public func bitAnd(_ other: Node) -> Node { OperatorNode("&", self, other) }
    /// Bitwise or.
    public func bitOr(_ other: Node) -> Node { OperatorNode("|", self, other) }
    /// Bitwise xor.
    public func bitXor(_ other: Node) -> Node { OperatorNode("^", self, other) }
    /// Bitwise not.
    public func bitNot() -> Node { OperatorNode("~", self) }
    /// Shifts left.
    public func shiftLeft(_ other: Node) -> Node { OperatorNode("<<", self, other) }
    /// Shifts right.
    public func shiftRight(_ other: Node) -> Node { OperatorNode(">>", self, other) }

    // MARK: Assignment

    /// Assigns a source node to this node.
    public func assign(_ source: Node) -> AssignNode { AssignNode(self, source) }
    /// Assigns a scalar to this node.
    public func assign(_ value: Float) -> AssignNode { AssignNode(self, ConstNode(float: value)) }
    /// Adds and assigns a node.
    public func addAssign(_ other: Node) -> AssignNode { assign(add(other)) }
    /// Adds and assigns a scalar.
    public func addAssign(_ value: Float) -> AssignNode { assign(add(value)) }
    /// Subtracts and assigns a node.
    public func subAssign(_ other: Node) -> AssignNode { assign(sub(other)) }
    /// Subtracts and assigns a scalar.
    public func subAssign(_ value: Float) -> AssignNode { assign(sub(value)) }
    /// Multiplies and assigns a node.
    public func mulAssign(_ other: Node) -> AssignNode { assign(self.mul(other)) }
    /// Multiplies and assigns a scalar.
    public func mulAssign(_ value: Float) -> AssignNode { assign(self.mul(ConstNode(float: value))) }
    /// Divides and assigns a node.
    public func divAssign(_ other: Node) -> AssignNode { assign(div(other)) }
    /// Divides and assigns a scalar.
    public func divAssign(_ value: Float) -> AssignNode { assign(div(value)) }
    /// Modulo and assign.
    public func modAssign(_ other: Node) -> AssignNode { assign(mod(other)) }
    /// Modulo and assign.
    public func modAssign(_ value: Float) -> AssignNode { assign(mod(value)) }

    // MARK: Math methods

    /// Returns the absolute value.
    public func abs() -> Node { MathNode(MathNode.abs, self) }
    /// Returns the sign.
    public func sign() -> Node { MathNode(MathNode.sign, self) }
    /// Returns the floor.
    public func floor() -> Node { MathNode(MathNode.floor, self) }
    /// Returns the ceiling.
    public func ceil() -> Node { MathNode(MathNode.ceil, self) }
    /// Returns the fractional part.
    public func fract() -> Node { MathNode(MathNode.fract, self) }
    /// Returns the square root.
    public func sqrt() -> Node { MathNode(MathNode.sqrt, self) }
    /// Returns the inverse square root.
    public func inverseSqrt() -> Node { MathNode(MathNode.inverseSqrt, self) }
    /// Returns the sine.
    public func sin() -> Node { MathNode(MathNode.sin, self) }
    /// Returns the cosine.
    public func cos() -> Node { MathNode(MathNode.cos, self) }
    /// Returns the tangent.
    public func tan() -> Node { MathNode(MathNode.tan, self) }
    /// Returns the arc sine.
    public func asin() -> Node { MathNode(MathNode.asin, self) }
    /// Returns the arc cosine.
    public func acos() -> Node { MathNode(MathNode.acos, self) }
    /// Returns the arc tangent.
    public func atan() -> Node { MathNode(MathNode.atan, self) }
    /// Returns the two-argument arc tangent.
    public func atan(_ other: Node) -> Node { MathNode(MathNode.atan, self, other) }
    /// Returns the hyperbolic sine.
    public func sinh() -> Node { MathNode(MathNode.sinh, self) }
    /// Returns the hyperbolic cosine.
    public func cosh() -> Node { MathNode(MathNode.cosh, self) }
    /// Returns the hyperbolic tangent.
    public func tanh() -> Node { MathNode(MathNode.tanh, self) }
    /// Returns the inverse hyperbolic sine.
    public func asinh() -> Node { MathNode(MathNode.asinh, self) }
    /// Returns the inverse hyperbolic cosine.
    public func acosh() -> Node { MathNode(MathNode.acosh, self) }
    /// Returns the inverse hyperbolic tangent.
    public func atanh() -> Node { MathNode(MathNode.atanh, self) }
    /// Returns the cube root.
    public func cbrt() -> Node { self.sign().mul(self.abs().pow(ConstNode(float: 1.0 / 3.0))) }
    /// Increments a variable node and returns its pre-mutation value.
    public func increment() -> Node { IncrementNode(self, isIncrement: true, isPrefix: false) }
    /// Increments a variable node and returns its post-mutation value.
    public func incrementBefore() -> Node { IncrementNode(self, isIncrement: true, isPrefix: true) }
    /// Decrements a variable node and returns its pre-mutation value.
    public func decrement() -> Node { IncrementNode(self, isIncrement: false, isPrefix: false) }
    /// Decrements a variable node and returns its post-mutation value.
    public func decrementBefore() -> Node { IncrementNode(self, isIncrement: false, isPrefix: true) }
    /// Returns e raised to the input power.
    public func exp() -> Node { MathNode(MathNode.exp, self) }
    /// Returns 2 raised to the input power.
    public func exp2() -> Node { MathNode(MathNode.exp2, self) }
    /// Returns the natural logarithm.
    public func log() -> Node { MathNode(MathNode.log, self) }
    /// Returns the base-2 logarithm.
    public func log2() -> Node { MathNode(MathNode.log2, self) }
    /// Returns the rounded value.
    public func round() -> Node { MathNode(MathNode.round, self) }
    /// Returns the truncated value.
    public func trunc() -> Node { MathNode(MathNode.trunc, self) }
    /// Returns the reciprocal.
    public func reciprocal() -> Node { MathNode(MathNode.reciprocal, self) }
    /// Returns one minus the value.
    public func oneMinus() -> Node { MathNode(MathNode.oneMinus, self) }
    /// Returns the degrees value.
    public func degrees() -> Node { MathNode(MathNode.degrees, self) }
    /// Returns the radians value.
    public func radians() -> Node { MathNode(MathNode.radians, self) }
    /// Normalizes the node.
    public func normalize() -> Node { MathNode(MathNode.normalize, self) }
    /// Returns the length.
    public func length() -> Node { MathNode(MathNode.length, self) }
    /// Returns the squared length.
    public func lengthSq() -> Node { self.dot(self) }
    /// Returns the distance to another node.
    public func distance(_ other: Node) -> Node { MathNode(MathNode.distance, self, other) }
    /// Returns the dot product.
    public func dot(_ other: Node) -> Node { MathNode(MathNode.dot, self, other) }
    /// Returns the cross product.
    public func cross(_ other: Node) -> Node { MathNode(MathNode.cross, self, other) }
    /// Raises to a power.
    public func pow(_ other: Node) -> Node { MathNode(MathNode.pow, self, other) }
    /// Raises to a scalar power.
    public func pow(_ value: Float) -> Node { MathNode(MathNode.pow, self, ConstNode(float: value)) }
    /// Mixes with another node by a factor.
    public func mix(_ other: Node, _ t: Node) -> Node { MathNode(MathNode.mix, self, other, t) }
    /// Mixes with another node by a scalar factor.
    public func mix(_ other: Node, _ t: Float) -> Node { MathNode(MathNode.mix, self, other, ConstNode(float: t)) }
    /// Clamps between two nodes.
    public func clamp(_ low: Node, _ high: Node) -> Node { MathNode(MathNode.clamp, self, low, high) }
    /// Clamps between scalar bounds.
    public func clamp(_ low: Float, _ high: Float) -> Node {
        MathNode(MathNode.clamp, self, ConstNode(float: low), ConstNode(float: high))
    }
    /// Clamps to the unit range.
    public func saturate() -> Node { MathNode(MathNode.saturate, self) }
    /// Returns the minimum with another node.
    public func min(_ other: Node) -> Node { MathNode(MathNode.min, self, other) }
    /// Returns the minimum with a scalar.
    public func min(_ value: Float) -> Node { MathNode(MathNode.min, self, ConstNode(float: value)) }
    /// Returns the maximum with another node.
    public func max(_ other: Node) -> Node { MathNode(MathNode.max, self, other) }
    /// Returns the maximum with a scalar.
    public func max(_ value: Float) -> Node { MathNode(MathNode.max, self, ConstNode(float: value)) }
    /// Steps by an edge.
    public func step(_ edge: Node) -> Node { MathNode(MathNode.step, edge, self) }
    /// Steps by a scalar edge.
    public func step(_ edge: Float) -> Node { MathNode(MathNode.step, ConstNode(float: edge), self) }
    /// Smooth-steps between bounds.
    public func smoothstep(_ low: Node, _ high: Node) -> Node { MathNode(MathNode.smoothstep, low, high, self) }
    /// Reflects about a normal.
    public func reflect(_ normal: Node) -> Node { MathNode(MathNode.reflect, self, normal) }
    /// Refracts through a normal.
    public func refract(_ normal: Node, _ eta: Node) -> Node { MathNode(MathNode.refract, self, normal, eta) }
    /// Returns the absolute difference to another node.
    public func difference(_ other: Node) -> Node { MathNode(MathNode.difference, self, other) }
    /// Tests whether all components are true.
    public func all() -> Node { MathNode(MathNode.all, self) }
    /// Tests whether any component is true.
    public func any() -> Node { MathNode(MathNode.any, self) }
    /// Returns the screen-space x derivative.
    public func dFdx() -> Node { MathNode(MathNode.dFdx, self) }
    /// Returns the screen-space y derivative.
    public func dFdy() -> Node { MathNode(MathNode.dFdy, self) }
    /// Returns the derivative width.
    public func fwidth() -> Node { MathNode(MathNode.fwidth, self) }
    /// Transposes a matrix.
    public func transpose() -> Node { MathNode(MathNode.transpose, self) }
    /// Returns the matrix determinant.
    public func determinant() -> Node { MathNode(MathNode.determinant, self) }
    /// Returns the matrix inverse.
    public func inverse() -> Node { MathNode(MathNode.inverse, self) }
    /// Faces a direction.
    public func faceForward(_ viewDir: Node, _ ref: Node) -> Node {
        MathNode(MathNode.faceForward, self, viewDir, ref)
    }
    /// Transforms a direction by a matrix.
    public func transformDirection(_ matrix: Node) -> Node {
        MathNode(MathNode.transformDirection, self, matrix)
    }

    // MARK: Type conversions

    /// Converts to float.
    public func toFloat() -> Node { ConvertNode(self, convertTo: "float") }
    /// Converts to int.
    public func toInt() -> Node { ConvertNode(self, convertTo: "int") }
    /// Converts to unsigned int.
    public func toUint() -> Node { ConvertNode(self, convertTo: "uint") }
    /// Converts to bool.
    public func toBool() -> Node { ConvertNode(self, convertTo: "bool") }
    /// Converts to vec2.
    public func toVec2() -> Node { ConvertNode(self, convertTo: "vec2") }
    /// Converts to vec3.
    public func toVec3() -> Node { ConvertNode(self, convertTo: "vec3") }
    /// Converts to vec4.
    public func toVec4() -> Node { ConvertNode(self, convertTo: "vec4") }
    /// Converts to color.
    public func toColor() -> Node { ConvertNode(self, convertTo: "color") }

    // MARK: Variables and selections

    /// Declares a mutable variable holding this node.
    public func toVar(_ name: String? = nil) -> VarNode {
        VarNode(self, name: name, readOnly: false)
    }
    /// Declares a read-only variable holding this node.
    public func toConst(_ name: String? = nil) -> VarNode {
        VarNode(self, name: name, readOnly: true)
    }
    /// Interpolates this node between stages.
    public func toVarying(_ name: String = "") -> VaryingNode {
        VaryingNode(self, name: name)
    }
    /// Selects this value when the current node condition is true.
    public func select(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode {
        ConditionalNode(self, ifTrue, elseNode)
    }
    /// Alias for `select`.
    public func cond(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode {
        ConditionalNode(self, ifTrue, elseNode)
    }
    /// Extracts a swizzle from this node.
    public func split(_ components: String) -> SplitNode {
        SplitNode(self, components: components)
    }
    /// Returns a member node for a structure member name.
    public func get(_ member: String) -> MemberNode {
        MemberNode(self, member)
    }

    /// The x component.
    public var x: Node { SplitNode(self, components: "x") }
    /// The y component.
    public var y: Node { SplitNode(self, components: "y") }
    /// The z component.
    public var z: Node { SplitNode(self, components: "z") }
    /// The w component.
    public var w: Node { SplitNode(self, components: "w") }
    /// The red component.
    public var r: Node { SplitNode(self, components: "x") }
    /// The green component.
    public var g: Node { SplitNode(self, components: "y") }
    /// The blue component.
    public var b: Node { SplitNode(self, components: "z") }
    /// The alpha component.
    public var a: Node { SplitNode(self, components: "w") }
    /// The xy swizzle.
    public var xy: Node { SplitNode(self, components: "xy") }
    /// The xz swizzle.
    public var xz: Node { SplitNode(self, components: "xz") }
    /// The yz swizzle.
    public var yz: Node { SplitNode(self, components: "yz") }
    /// The xyz swizzle.
    public var xyz: Node { SplitNode(self, components: "xyz") }
    /// The rgb swizzle.
    public var rgb: Node { SplitNode(self, components: "xyz") }
    /// The rgba swizzle.
    public var rgba: Node { SplitNode(self, components: "xyzw") }
    /// The st swizzle.
    public var st: Node { SplitNode(self, components: "xy") }
}

/// Named TSL constants.
public enum TSL: Sendable {
    /// The float constant pi.
    nonisolated(unsafe) public static let PI: ConstNode = ConstNode(Float.pi, nodeType: "float")
    /// The float constant two pi.
    nonisolated(unsafe) public static let TWO_PI: ConstNode = ConstNode(Float.pi * 2, nodeType: "float")
    /// The float constant half pi.
    nonisolated(unsafe) public static let HALF_PI: ConstNode = ConstNode(Float.pi * 0.5, nodeType: "float")
    /// The float epsilon constant.
    nonisolated(unsafe) public static let EPSILON: ConstNode = ConstNode(Float(1e-6), nodeType: "float")
    /// The float infinity constant.
    nonisolated(unsafe) public static let INFINITY: ConstNode = ConstNode(Float(1e6), nodeType: "float")
}
