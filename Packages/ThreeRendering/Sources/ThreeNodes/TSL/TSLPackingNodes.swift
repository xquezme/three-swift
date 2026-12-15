import CoreGraphics
import Foundation

// MARK: - Integer vector construction

/// Builds an integer vector from component nodes.
final class IntegerVectorNode: Node {
    /// The vector type name, such as `uvec4` or `ivec4`.
    let vectorType: String
    /// The component nodes.
    let components: [Node]

    init(_ vectorType: String, _ components: [Node]) {
        self.vectorType = vectorType
        self.components = components
        super.init(vectorType)
    }

    override func childNodes() -> [Node] {
        components
    }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        vectorType
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let componentType = builder.getComponentType(vectorType)
        let msl = builder.mslType(vectorType) ?? vectorType
        let args = components.map { builder.build($0, componentType) }
        return "\(msl)(\(args.joined(separator: ", ")))"
    }
}

// MARK: - Packed 4x8 integer operations

extension Node {
    fileprivate func packedByte(_ shift: Int) -> Node {
        var value = self.toUint()
        if shift > 0 {
            value = value.shiftRight(ConstNode(uint: shift))
        }
        return value.bitAnd(ConstNode(uint: 0xff))
    }
}

extension Node {
    fileprivate func packUnsignedBytes() -> Node {
        let x = self.x.toUint().bitAnd(ConstNode(uint: 0xff))
        let y = self.y.toUint().bitAnd(ConstNode(uint: 0xff)).shiftLeft(ConstNode(uint: 8))
        let z = self.z.toUint().bitAnd(ConstNode(uint: 0xff)).shiftLeft(ConstNode(uint: 16))
        let w = self.w.toUint().bitAnd(ConstNode(uint: 0xff)).shiftLeft(ConstNode(uint: 24))
        return x.bitOr(y).bitOr(z).bitOr(w)
    }
}

extension Node {
    fileprivate func signExtendedByte(_ shift: Int) -> Node {
        let shifted = self.toUint().shiftLeft(ConstNode(uint: 24 - shift))
        let signed = BitcastNode(shifted, "int")
        return signed.shiftRight(ConstNode(uint: 24))
    }
}
extension Node {
    /// Computes the dot product of four unsigned 8-bit components packed into each input.
    public func dot4U8Packed(_ b: Node) -> Node {
        let ua = self.unpack4xU8()
        let ub = b.unpack4xU8()
        return ua.x.mul(ub.x)
            .add(ua.y.mul(ub.y))
            .add(ua.z.mul(ub.z))
            .add(ua.w.mul(ub.w))
    }
}
extension Node {
    /// Computes the dot product of four signed 8-bit components packed into each input.
    public func dot4I8Packed(_ b: Node) -> Node {
        let ia = self.unpack4xI8()
        let ib = b.unpack4xI8()
        return ia.x.mul(ib.x)
            .add(ia.y.mul(ib.y))
            .add(ia.z.mul(ib.z))
            .add(ia.w.mul(ib.w))
    }
}
extension Node {
    /// Packs the least significant 8 bits of four signed integers into a `uint`.
    public func pack4xI8() -> Node {
        (self).packUnsignedBytes()
    }
}
extension Node {
    /// Clamps four signed integers to the signed 8-bit range and packs them into a `uint`.
    public func pack4xI8Clamp() -> Node {
        let clamped = IntegerVectorNode(
            "ivec4",
            [
                self.x.max(ConstNode(int: -128)).min(ConstNode(int: 127)),
                self.y.max(ConstNode(int: -128)).min(ConstNode(int: 127)),
                self.z.max(ConstNode(int: -128)).min(ConstNode(int: 127)),
                self.w.max(ConstNode(int: -128)).min(ConstNode(int: 127)),
            ],
        )
        return clamped.pack4xI8()
    }
}
extension Node {
    /// Packs the least significant 8 bits of four unsigned integers into a `uint`.
    public func pack4xU8() -> Node {
        (self).packUnsignedBytes()
    }
}
extension Node {
    /// Clamps four unsigned integers to the unsigned 8-bit range and packs them into a `uint`.
    public func pack4xU8Clamp() -> Node {
        let clamped = IntegerVectorNode(
            "uvec4",
            [
                self.x.max(ConstNode(uint: 0)).min(ConstNode(uint: 255)),
                self.y.max(ConstNode(uint: 0)).min(ConstNode(uint: 255)),
                self.z.max(ConstNode(uint: 0)).min(ConstNode(uint: 255)),
                self.w.max(ConstNode(uint: 0)).min(ConstNode(uint: 255)),
            ],
        )
        return clamped.pack4xU8()
    }
}
extension Node {
    /// Unpacks a `uint` into four sign-extended signed 8-bit components.
    public func unpack4xI8() -> Node {
        IntegerVectorNode(
            "ivec4",
            [
                (self).signExtendedByte(0),
                (self).signExtendedByte(8),
                (self).signExtendedByte(16),
                (self).signExtendedByte(24),
            ],
        )
    }
}
extension Node {
    /// Unpacks a `uint` into four zero-extended unsigned 8-bit components.
    public func unpack4xU8() -> Node {
        IntegerVectorNode(
            "uvec4",
            [
                (self).packedByte(0),
                (self).packedByte(8),
                (self).packedByte(16),
                (self).packedByte(24),
            ],
        )
    }
}

// MARK: - Float packing

/// Packs floating-point components of a vector into an unsigned 32-bit integer.
public final class PackFloatNode: Node {
    /// The numeric encoding, such as `snorm`, `unorm`, or `float16`.
    public let encoding: String
    /// The vector node to pack.
    public let vectorNode: Node
    /// The component layout, either `2x16` or `4x8`.
    public let layout: String

    /// Creates a pack float node.
    public init(_ encoding: String, _ vectorNode: Node, layout: String = "2x16") {
        self.encoding = encoding
        self.vectorNode = vectorNode
        self.layout = layout
        super.init("uint")
    }

    /// Whether this object is a pack float node.
    public var isPackFloatNode: Bool { true }

    override public func childNodes() -> [Node] {
        [vectorNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        "uint"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let inputType = layout == "4x8" ? "vec4" : "vec2"
        let snippet = builder.build(vectorNode, inputType)
        if encoding == "float16" {
            return "as_type<uint>(half2(\(snippet)))"
        }
        return "pack_float_to_\(encoding)\(layout)(\(snippet))"
    }
}

/// Unpacks floating-point components of a vector from an unsigned 32-bit integer.
public final class UnpackFloatNode: Node {
    /// The numeric encoding, such as `snorm`, `unorm`, or `float16`.
    public let encoding: String
    /// The unsigned integer node to unpack.
    public let uintNode: Node
    /// The component layout, either `2x16` or `4x8`.
    public let layout: String

    /// Creates an unpack float node.
    public init(_ encoding: String, _ uintNode: Node, layout: String = "2x16") {
        self.encoding = encoding
        self.uintNode = uintNode
        self.layout = layout
        super.init()
    }

    /// Whether this object is an unpack float node.
    public var isUnpackFloatNode: Bool { true }

    override public func childNodes() -> [Node] {
        [uintNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        layout == "4x8" ? "vec4" : "vec2"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet = builder.build(uintNode, "uint")
        if encoding == "float16" {
            return "float2(as_type<half2>(\(snippet)))"
        }
        return "unpack_\(encoding)\(layout)_to_float(\(snippet))"
    }
}
extension Node {
    /// Packs a normalized signed 2-component vector into 16-bit components.
    public func packSnorm2x16() -> PackFloatNode {
        PackFloatNode("snorm", self)
    }
}
extension Node {
    /// Unpacks normalized signed 16-bit components into a 2-component vector.
    public func unpackSnorm2x16() -> UnpackFloatNode {
        UnpackFloatNode("snorm", self)
    }
}
extension Node {
    /// Packs a normalized unsigned 2-component vector into 16-bit components.
    public func packUnorm2x16() -> PackFloatNode {
        PackFloatNode("unorm", self)
    }
}
extension Node {
    /// Unpacks normalized unsigned 16-bit components into a 2-component vector.
    public func unpackUnorm2x16() -> UnpackFloatNode {
        UnpackFloatNode("unorm", self)
    }
}
extension Node {
    /// Packs a 2-component vector into half-precision components.
    public func packHalf2x16() -> PackFloatNode {
        PackFloatNode("float16", self)
    }
}
extension Node {
    /// Unpacks half-precision components into a 2-component vector.
    public func unpackHalf2x16() -> UnpackFloatNode {
        UnpackFloatNode("float16", self)
    }
}
extension Node {
    /// Packs a normalized signed 4-component vector into 8-bit components.
    public func packSnorm4x8() -> PackFloatNode {
        PackFloatNode("snorm", self, layout: "4x8")
    }
}
extension Node {
    /// Unpacks normalized signed 8-bit components into a 4-component vector.
    public func unpackSnorm4x8() -> UnpackFloatNode {
        UnpackFloatNode("snorm", self, layout: "4x8")
    }
}
extension Node {
    /// Packs a normalized unsigned 4-component vector into 8-bit components.
    public func packUnorm4x8() -> PackFloatNode {
        PackFloatNode("unorm", self, layout: "4x8")
    }
}
extension Node {
    /// Unpacks normalized unsigned 8-bit components into a 4-component vector.
    public func unpackUnorm4x8() -> UnpackFloatNode {
        UnpackFloatNode("unorm", self, layout: "4x8")
    }
}

// MARK: - Normal packing and hash
extension Node {
    /// Packs a normal vector into a color value.
    public func packNormalToRGB() -> Node {
        self.mul(0.5).add(0.5)
    }
}
extension Node {
    /// Unpacks a color value into a normal vector.
    public func unpackRGBToNormal() -> Node {
        self.mul(2.0).sub(1.0)
    }
}
extension Node {
    /// Unpacks a tangent-space normal from its X and Y components.
    public func unpackNormal() -> Node {
        let z = ConstNode(float: 1).sub(self.dot(self)).saturate().sqrt()
        return self.x.vec3(self.y, z)
    }
}

/// Converts a float value to an unsigned integer by truncation.
private final class FloatToUintNode: Node {
    private let node: Node

    init(_ node: Node) {
        self.node = node
        super.init("uint")
    }

    override func childNodes() -> [Node] {
        [node]
    }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        "uint"
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        "uint(\(builder.build(node, "float")))"
    }
}
extension Node {
    /// Generates a hash value in the range `[0, 1]` from a seed.
    public func hash() -> Node {
        let state = FloatToUintNode(self).mul(ConstNode(uint: 747_796_405)).add(ConstNode(uint: 2_891_336_453))
        let word = state.shiftRight(state.shiftRight(ConstNode(uint: 28)).add(ConstNode(uint: 4)))
            .bitXor(state)
            .mul(ConstNode(uint: 277_803_737))
        let result = word.shiftRight(ConstNode(uint: 22)).bitXor(word)
        return result.toFloat().mul(1.0 / 4294967296.0)
    }
}
