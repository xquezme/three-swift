import Foundation
extension Node {
    /// Returns a phase-shifted sinus curve that starts and ends at zero.
    public func sinc(_ k: Node) -> Node {
        let arg = TSL.PI.mul(k.mul(self).sub(ConstNode(float: 1))).abs().max(TSL.EPSILON)
        return arg.sin().div(arg)
    }
}
extension Node {
    /// Remaps the `[0, 1]` interval to `[0, 1]` with corners at zero and center at one.
    public func parabola(_ k: Node) -> Node {
        ConstNode(float: 4).mul(self.mul(ConstNode(float: 1).sub(self))).pow(k)
    }
}

// MARK: - Oscillators
extension Node {
    /// Returns a sine wave oscillation from a time value.
    public func oscSine() -> Node {
        self.add(0.75).mul(TSL.TWO_PI).sin().mul(0.5).add(0.5)
    }
}
extension Node {
    /// Returns a square wave oscillation from a time value.
    public func oscSquare() -> Node {
        self.fract().round()
    }
}
extension Node {
    /// Returns a triangle wave oscillation from a time value.
    public func oscTriangle() -> Node {
        self.add(0.5).fract().mul(2).sub(1).abs()
    }
}
extension Node {
    /// Returns a sawtooth wave oscillation from a time value.
    public func oscSawtooth() -> Node {
        self.fract()
    }
}

// MARK: - Rotation

/// Applies a 2D or 3D rotation to a position node.
public final class RotateNode: Node {
    /// The position node to rotate.
    public let positionNode: Node
    /// The rotation angle or Euler rotation node.
    public let rotationNode: Node
    private var order: String

    /// Creates a rotate node.
    public init(_ positionNode: Node, _ rotationNode: Node, order: String = "XYZ") {
        self.positionNode = positionNode
        self.rotationNode = rotationNode
        self.order = order
        super.init()
    }

    /// Whether this object is a rotate node.
    public var isRotateNode: Bool { true }

    /// Sets the Euler rotation order.
    @discardableResult
    public func setOrder(_ value: String) -> Self {
        order = value
        return self
    }

    /// Returns the Euler rotation order.
    public func getOrder() -> String {
        order
    }

    override public func customCacheKey() -> Int {
        (order).nodeHash()
    }

    override public func childNodes() -> [Node] {
        [positionNode, rotationNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        positionNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let position = positionNode
        let rotation = rotationNode

        if type == "vec2" {
            let cosAngle = rotation.cos()
            let sinAngle = rotation.sin()
            let rotated = cosAngle.mul(position.x).sub(sinAngle.mul(position.y)).vec2(
                sinAngle.mul(position.x).add(cosAngle.mul(position.y))
            )
            return builder.build(rotated, "vec2")
        }

        var value: Node = position
        for axis in axes().reversed() {
            switch axis {
            case "X":
                let cosAngle = rotation.x.cos()
                let sinAngle = rotation.x.sin()
                value = value.x.vec3(
                    cosAngle.mul(value.y).sub(sinAngle.mul(value.z)),
                    sinAngle.mul(value.y).add(cosAngle.mul(value.z)),
                )
            case "Y":
                let cosAngle = rotation.y.cos()
                let sinAngle = rotation.y.sin()
                value = cosAngle.mul(value.x).add(sinAngle.mul(value.z)).vec3(
                    value.y,
                    cosAngle.mul(value.z).sub(sinAngle.mul(value.x)),
                )
            default:
                let cosAngle = rotation.z.cos()
                let sinAngle = rotation.z.sin()
                value = cosAngle.mul(value.x).sub(sinAngle.mul(value.y)).vec3(
                    sinAngle.mul(value.x).add(cosAngle.mul(value.y)),
                    value.z,
                )
            }
        }
        return builder.build(value, type)
    }

    private func axes() -> [String] {
        let letters = order.uppercased().filter { $0 == "X" || $0 == "Y" || $0 == "Z" }.map(String.init)
        return letters.count == 3 ? letters : ["X", "Y", "Z"]
    }
}
extension Node {
    /// Applies a rotation to a 2D or 3D position.
    public func rotate(_ rotation: Node, _ order: String = "XYZ") -> RotateNode {
        RotateNode(self, rotation, order: order)
    }
}

// MARK: - Bitcast

/// Reinterprets the bit representation of a value as another type.
public final class BitcastNode: Node {
    /// The value node to convert.
    public let valueNode: Node
    /// The target conversion type.
    public let conversionType: String
    /// The expected input type, when given.
    public let inputType: String?

    /// Creates a bitcast node.
    public init(_ valueNode: Node, _ conversionType: String, inputType: String? = nil) {
        self.valueNode = valueNode
        self.conversionType = conversionType
        self.inputType = inputType
        super.init()
    }

    /// Whether this object is a bitcast node.
    public var isBitcastNode: Bool { true }

    override public func childNodes() -> [Node] {
        [valueNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let inputType {
            _ = inputType
            let valueType = valueNode.getNodeType(builder)
            if builder.getTypeLength(valueType) == 1 { return conversionType }
            return builder.changeComponentType(valueType, conversionType)
        }
        return conversionType
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let sourceType: String
        if let inputType {
            let valueType = valueNode.getNodeType(builder)
            sourceType =
                builder.getTypeLength(valueType) == 1
                ? inputType
                : builder.changeComponentType(valueType, inputType)
        } else {
            sourceType = valueNode.getNodeType(builder)
        }
        let snippet = builder.build(valueNode, sourceType)
        let target = builder.mslType(type) ?? type
        return "as_type<\(target)>(\(snippet))"
    }
}
extension Node {
    /// Reinterprets the bits of a value in a new type.
    public func bitcast(_ type: String) -> BitcastNode {
        BitcastNode(self, type)
    }
}
extension Node {
    /// Reinterprets float bits as a signed integer.
    public func floatBitsToInt() -> BitcastNode {
        BitcastNode(self, "int", inputType: "float")
    }
}
extension Node {
    /// Reinterprets float bits as an unsigned integer.
    public func floatBitsToUint() -> BitcastNode {
        BitcastNode(self, "uint", inputType: "float")
    }
}
extension Node {
    /// Reinterprets signed integer bits as a float.
    public func intBitsToFloat() -> BitcastNode {
        BitcastNode(self, "float", inputType: "int")
    }
}
extension Node {
    /// Reinterprets unsigned integer bits as a float.
    public func uintBitsToFloat() -> BitcastNode {
        BitcastNode(self, "float", inputType: "uint")
    }
}

// MARK: - Bit counts

/// Counts the bits of an integer value.
public final class BitcountNode: Node {
    /// The bit count method name.
    public static let countTrailingZeros = "countTrailingZeros"
    /// The leading-zero count method name.
    public static let countLeadingZeros = "countLeadingZeros"
    /// The set-bit count method name.
    public static let countOneBits = "countOneBits"

    /// The bit count method.
    public let method: String
    /// The input value node.
    public let aNode: Node

    /// Creates a bit count node.
    public init(_ method: String, _ aNode: Node) {
        self.method = method
        self.aNode = aNode
        super.init()
    }

    /// Whether this object is a bit count node.
    public var isBitcountNode: Bool { true }

    override public func childNodes() -> [Node] {
        [aNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        aNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let inputType = aNode.getNodeType(builder)
        let snippet = builder.build(aNode, inputType)
        let component = builder.getComponentType(inputType)
        var value = snippet
        if component == "int" {
            let uintType = builder.changeComponentType(inputType, "uint")
            let uintTarget = builder.mslType(uintType) ?? uintType
            value = "as_type<\(uintTarget)>(\(snippet))"
        }
        let functionName: String
        switch method {
        case BitcountNode.countOneBits: functionName = "popcount"
        case BitcountNode.countLeadingZeros: functionName = "clz"
        default: functionName = "ctz"
        }
        let result = "\(functionName)(\(value))"
        if component == "int" {
            let target = builder.mslType(inputType) ?? inputType
            return "as_type<\(target)>(\(result))"
        }
        return result
    }
}
extension Node {
    /// Counts consecutive zero bits from the least significant bit.
    public func countTrailingZeros() -> BitcountNode {
        BitcountNode(BitcountNode.countTrailingZeros, self)
    }
}
extension Node {
    /// Counts consecutive zero bits from the most significant bit.
    public func countLeadingZeros() -> BitcountNode {
        BitcountNode(BitcountNode.countLeadingZeros, self)
    }
}
extension Node {
    /// Counts set bits in an integer value.
    public func countOneBits() -> BitcountNode {
        BitcountNode(BitcountNode.countOneBits, self)
    }
}
