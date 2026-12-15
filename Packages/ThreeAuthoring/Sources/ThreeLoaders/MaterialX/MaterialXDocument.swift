import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeTextures

// MARK: - Constants and value helpers

private let materialXDefaultDocumentColorSpace = "lin_rec709"
private let materialXIdentityMat3Values: [Float] = [1, 0, 0, 0, 1, 0, 0, 0, 1]
private let materialXIdentityMat4Values: [Float] = [
    1, 0, 0, 0,
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1,
]
private let materialXMatrixInverseEpsilon: Float = 1e-8
private let materialXOutputChannels: [String: Int] = [
    "outx": 0, "outr": 0,
    "outy": 1, "outg": 1,
    "outz": 2, "outb": 2,
    "outw": 3, "outa": 3,
]
private let materialXBooleanOperatorOps: Set<String> = [
    "&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">=",
]
private let materialXScalarTypes: Set<String> = ["boolean", "integer", "float"]
private let materialXThreeComponentTypes: Set<String> = [
    "vector2", "vector3", "vector4", "color3", "color4",
]

extension Optional where Wrapped == String {
    fileprivate func materialXNodePath(parentPath: String) -> String {
        if parentPath.isEmpty {
            return self ?? ""
        }
        return parentPath + "/" + (self ?? "null")
    }
}

extension String {
    fileprivate func materialXParseValueVector() -> [Float] {
        self.split { character in
            character == "," || character == "|" || character.isWhitespace
        }.map { part in
            Float(String(part)) ?? Float.nan
        }
    }
}

extension Int {
    fileprivate func materialXCreateMatrixNode(values: [Float]) -> Node? {
        let expectedLength = self * self
        guard values.count == expectedLength else { return nil }
        var reordered: [Float] = []
        reordered.reserveCapacity(expectedLength)
        for row in 0..<self {
            for column in 0..<self {
                reordered.append(values[column * self + row])
            }
        }
        if self == 3 {
            return Matrix3Node(
                Matrix3(
                    reordered[0],
                    reordered[1],
                    reordered[2],
                    reordered[3],
                    reordered[4],
                    reordered[5],
                    reordered[6],
                    reordered[7],
                    reordered[8],
                )
            )
        }
        return Matrix4Node(
            Matrix4(
                reordered[0],
                reordered[1],
                reordered[2],
                reordered[3],
                reordered[4],
                reordered[5],
                reordered[6],
                reordered[7],
                reordered[8],
                reordered[9],
                reordered[10],
                reordered[11],
                reordered[12],
                reordered[13],
                reordered[14],
                reordered[15],
            )
        )
    }
}

extension Int {
    fileprivate func materialXCreateMatrixNodeFromRowMajor(values: [Float]) -> Node? {
        guard values.count == self * self else { return nil }
        if self == 3 {
            return Matrix3Node(
                Matrix3(
                    values[0],
                    values[1],
                    values[2],
                    values[3],
                    values[4],
                    values[5],
                    values[6],
                    values[7],
                    values[8],
                )
            )
        }
        return Matrix4Node(
            Matrix4(
                values[0],
                values[1],
                values[2],
                values[3],
                values[4],
                values[5],
                values[6],
                values[7],
                values[8],
                values[9],
                values[10],
                values[11],
                values[12],
                values[13],
                values[14],
                values[15],
            )
        )
    }
}

extension MaterialXNodeDefInput {
    fileprivate func materialXHasDefaultValue() -> Bool {
        guard let value = self.value else { return false }
        return !value.isEmpty || self.type == "string"
    }
}

extension String {
    fileprivate func materialXCreateStringNode() -> Node {
        ConstNode(self, nodeType: "string")
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXCreateValueNode(value: String) -> Node {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        switch self {
        case "boolean":
            let normalized = trimmed.lowercased()
            return ConstNode(bool: normalized == "true" || normalized == "1")
        case "matrix33":
            if let node = (3).materialXCreateMatrixNode(values: (trimmed).materialXParseValueVector()) {
                return node
            }
            return Matrix3Node(Matrix3())
        case "matrix44":
            if let node = (4).materialXCreateMatrixNode(values: (trimmed).materialXParseValueVector()) {
                return node
            }
            return Matrix4Node(Matrix4())
        case "string", "filename":
            return (trimmed).materialXCreateStringNode()
        case "integer":
            let values = (trimmed).materialXParseValueVector()
            let first = values.first ?? 0
            return ConstNode(int: first.isFinite ? Int(first) : 0)
        case "float":
            let values = (trimmed).materialXParseValueVector()
            return ConstNode(float: values.first ?? 0)
        case "vector2":
            let values = (trimmed).materialXParseValueVector()
            if values.count >= 2 { return ConstNode(float: values[0]).vec2(values[1]) }
            if let first = values.first { return ConstNode(float: first).vec2(first) }
            return Vector2Node()
        case "vector3":
            let values = (trimmed).materialXParseValueVector()
            if values.count >= 3 { return ConstNode(float: values[0]).vec3(values[1], values[2]) }
            if let first = values.first { return ConstNode(float: first).vec3(first, first) }
            return Vector3Node()
        case "color3":
            let values = (trimmed).materialXParseValueVector()
            if values.count >= 3 { return ColorNode(r: values[0], g: values[1], b: values[2]) }
            if let first = values.first { return ColorNode(r: first, g: first, b: first) }
            return ColorNode(r: 0, g: 0, b: 0)
        case "vector4", "color4":
            let values = (trimmed).materialXParseValueVector()
            if values.count >= 4 { return Vector4Node(values[0], values[1], values[2], values[3]) }
            if values.count == 3 { return Vector4Node(values[0], values[1], values[2], 0) }
            if let first = values.first { return Vector4Node(first, first, first, first) }
            return Vector4Node()
        default:
            return ConstNode(float: 0)
        }
    }
}

extension Node {
    fileprivate func materialXElementNode(_ index: Int) -> Node {
        let components = ["x", "y", "z", "w"]
        let safeIndex = Swift.max(0, Swift.min(index, components.count - 1))
        return SplitNode(self, components: components[safeIndex])
    }
}

extension Node {
    fileprivate func materialXToVec3Channels() -> Node {
        (self).materialXElementNode(0).vec3((self).materialXElementNode(1), (self).materialXElementNode(2))
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXZeroNodeForType() -> Node {
        switch self {
        case "vector2": return Vector2Node(0, 0)
        case "vector3", "color3": return Vector3Node(0, 0, 0)
        case "vector4", "color4": return Vector4Node(0, 0, 0, 0)
        default: return ConstNode(float: 0)
        }
    }
}

extension Node {
    fileprivate func materialXToTextureDefaultNode(type: String?) -> Node {
        switch type {
        case "vector2":
            return (self).materialXElementNode(0).vec4(
                (self).materialXElementNode(1),
                ConstNode(float: 0),
                ConstNode(float: 1),
            )
        case "vector3", "color3":
            return (self).materialXElementNode(0).vec4(
                (self).materialXElementNode(1),
                (self).materialXElementNode(2),
                ConstNode(float: 1),
            )
        case "vector4", "color4":
            return ConvertNode(self, convertTo: "vec4")
        default:
            return self.vec4(ConstNode(float: 0), ConstNode(float: 0), ConstNode(float: 1))
        }
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXStringValue() -> String? {
        guard let self else { return nil }
        if let constant = self as? ConstNode, let value = constant.value as? String {
            return value
        }
        return nil
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXGetConstNumber() -> Float? {
        guard let self else { return nil }
        if let constant = self as? ConstNode {
            return MaterialXDocumentPrivateSupport.materialXConstantNumber(constant.value)
        }
        if let convert = self as? ConvertNode {
            return ((convert.node) as Node?).materialXGetConstNumber()
        }
        if let vector = self as? Vector2Node, let value = vector.value {
            return Swift.abs(value.x - value.y) <= 1e-6 ? value.x : nil
        }
        if let vector = self as? Vector3Node, let value = vector.value {
            return (Swift.abs(value.x - value.y) <= 1e-6 && Swift.abs(value.y - value.z) <= 1e-6) ? value.x : nil
        }
        if let vector = self as? Vector4Node, let value = vector.value {
            let equalXYZ = Swift.abs(value.x - value.y) <= 1e-6 && Swift.abs(value.y - value.z) <= 1e-6
            return equalXYZ ? value.x : nil
        }
        return nil
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXGetConstInt() -> Int? {
        guard let number = ((self) as Node?).materialXGetConstNumber() else { return nil }
        return Int(number)
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXIsMeaningfulNode(target: Float = 0) -> Bool {
        guard let self else { return false }
        guard let number = ((self) as Node?).materialXGetConstNumber() else { return true }
        return Swift.abs(number - target) > 1e-6
    }
}

extension Optional where Wrapped == Node {
    fileprivate func materialXIsEffectivelyZero() -> Bool {
        guard let self else { return true }
        guard let number = ((self) as Node?).materialXGetConstNumber() else { return false }
        return Swift.abs(number) <= 1e-6
    }
}

extension Node {
    fileprivate func materialXToBooleanNode() -> Node {
        if self.nodeType == "bool" { return self }
        if let operatorNode = self as? OperatorNode, materialXBooleanOperatorOps.contains(operatorNode.op) {
            return self
        }
        if let constant = self as? ConstNode {
            if let value = constant.value as? Bool { return ConstNode(bool: value) }
            if let number = MaterialXDocumentPrivateSupport.materialXConstantNumber(constant.value) {
                return ConstNode(bool: number != 0)
            }
            if let value = constant.value as? String {
                let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                return ConstNode(bool: normalized == "true" || normalized == "1")
            }
        }
        return self.notEqual(ConstNode(float: 0))
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXNormalizeSpaceName(fallback: String = "world") -> String {
        guard let self else { return fallback }
        let normalized = self.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized.isEmpty { return fallback }
        if normalized == "world" { return "world" }
        if normalized == "object" || normalized == "model" { return "object" }
        return fallback
    }
}

extension Node {
    fileprivate func materialXFlipUvY() -> Node {
        (self).materialXElementNode(0).vec2(ConstNode(float: 1).sub((self).materialXElementNode(1)))
    }
}

extension Node {
    fileprivate func materialXIdentityUv() -> Node {
        self
    }
}

extension Node {
    fileprivate func materialXFlipUvYSpace() -> Node {
        (self).materialXFlipUvY()
    }
}

extension Node {
    fileprivate func materialXIdentityUvSpace() -> Node {
        (self).materialXIdentityUv()
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXViewDirection() -> Node {
        let outputSpace = ((self) as String?).materialXNormalizeSpaceName(fallback: "world")
        let worldDirection = PositionNode(.world).sub(CameraNode(.position)).normalize()
        if outputSpace == "world" {
            return worldDirection
        }
        return worldDirection.mul(MaterialXMatrix3FromMatrix4Node(ModelNode(.worldMatrix))).normalize()
    }
}

extension String {
    fileprivate func materialXGeomPropNode(helper: @escaping (@Sendable (Node) -> Node)) -> Node? {
        if let range = self.range(of: #"^UV(\d+)$"#, options: .regularExpression) {
            let digits = self[range].dropFirst(2)
            if let index = Int(digits) {
                return helper(UVNode(index))
            }
        }
        switch self {
        case "Pobject": return PositionNode(.local)
        case "Pworld": return PositionNode(.world)
        case "Nobject": return NormalNode(.local)
        case "Nworld": return NormalNode(.world)
        case "Tobject": return AttributeNode(.tangent, nodeType: "vec3")
        case "Tworld": return AttributeNode(.tangent, nodeType: "vec3")
        case "Bobject": return AttributeNode(.custom("bitangent"), nodeType: "vec3")
        case "Bworld": return AttributeNode(.custom("bitangent"), nodeType: "vec3")
        case "Vworld": return (("world") as String?).materialXViewDirection()
        default: return nil
        }
    }
}

extension String {
    fileprivate func materialXIsSvgURI() -> Bool {
        self.range(of: #"\.svg(?:$|[?#])"#, options: [.regularExpression, .caseInsensitive]) != nil
    }
}

extension Array where Element == Float {
    fileprivate func materialXInvertConstantMatrixValues(size: Int) -> [Float]? {
        guard self.count == size * size else { return nil }
        if size == 3 {
            var matrix = Matrix3()
            matrix.elements = self
            if Swift.abs(matrix.determinant()) < materialXMatrixInverseEpsilon { return nil }
            matrix.invert()
            matrix.transpose()
            return matrix.elements
        }
        if size == 4 {
            var matrix = Matrix4()
            matrix.elements = self
            if Swift.abs(matrix.determinant()) < materialXMatrixInverseEpsilon { return nil }
            matrix.invert()
            matrix.transpose()
            return matrix.elements
        }
        return nil
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXOutputChannel() -> Int {
        guard let self else { return 0 }
        return materialXOutputChannels[self] ?? 0
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXIsChannelOutput() -> Bool {
        guard let self else { return false }
        return materialXOutputChannels[self] != nil
    }
}

extension Node {
    fileprivate func materialXSrgbTextureToLinRec709() -> Node {
        func convertChannel(_ channel: Node) -> Node {
            let above = channel.greaterThan(ConstNode(float: 0.04045))
            let linearSegment = channel.div(12.92)
            let powSegment = channel.add(ConstNode(float: 0.055)).max(ConstNode(float: 0)).div(1.055).pow(2.4)
            return above.select(powSegment, linearSegment)
        }
        return convertChannel((self).materialXElementNode(0)).vec3(
            convertChannel((self).materialXElementNode(1)),
            convertChannel((self).materialXElementNode(2)),
        )
    }
}

extension Node {
    fileprivate func materialXApplySurfaceUnlitColorSpace() -> Node {
        (self).materialXSrgbTextureToLinRec709()
    }
}

@ThreeMemberwiseInit

// MARK: - Compile context

/// A node function registered in the MaterialX node library.
public struct MaterialXLibraryNode: Sendable {
    /// The node category name.
    public let name: String
    /// The ordered input names.
    public let params: [String]
    /// Whether the node function receives the MaterialX node as its final argument.
    @ThreeInit(default: false)
    public let usesNode: Bool
    /// The node function.
    public let nodeFunc: @Sendable ([Node], MaterialXNode?) -> Node
}

/// Shared node compilation context for a MaterialX document.
///
/// ```js
/// const uvNode = compileContext.getTexcoordNode( 0 );
/// ```
///
/// ```swift
/// let uvNode = compileContext.getTexcoordNode(0)
/// ```
public final class MaterialXCompileContext {
    /// Compile handlers keyed by MaterialX node category.
    public var compileRegistry: [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)]
    /// Node library entries keyed by MaterialX node category.
    public var nodeLibrary: [String: MaterialXLibraryNode]
    /// Maps a UV node into bottom-left UV space.
    public var mxToBottomLeftUvSpace: (@Sendable (Node) -> Node)
    /// Maps a UV node from bottom-left UV space.
    public var mxFromBottomLeftUvSpace: (@Sendable (Node) -> Node)
    /// Returns the texture coordinate node for an index.
    public var getTexcoordNode: (@Sendable (Int) -> Node)
    /// Returns the geometric property node for a name.
    public var getGeomPropNode: (@Sendable (String) -> Node?)
    /// Combines a UV scale, a UV offset, and a UV node.
    public var mxTransformUv: (@Sendable (Node, Node, Node) -> Node)
    /// Computes three hextile samples.
    public var mxHextileCoord:
        (
            @Sendable (Node, Node, Node, Node, Node, Node, Node) -> (
                coords: [Node], ddx: [Node], ddy: [Node], weights: Node
            )
        )
    /// Computes hextile blend weights.
    public var mxHextileComputeBlendWeights: (@Sendable (Node, Node, Node) -> Node)
    /// Inverts a constant matrix.
    public var invertConstantMatrixValues: (@Sendable ([Float], Int) -> [Float]?)
    /// The identity matrix values for a 3x3 matrix.
    public var identityMat3Values: [Float] = materialXIdentityMat3Values
    /// The identity matrix values for a 4x4 matrix.
    public var identityMat4Values: [Float] = materialXIdentityMat4Values

    /// Creates a compile context for a UV space.
    ///
    /// ```js
    /// const context = createMaterialXCompileContext( 'top-left' );
    /// ```
    ///
    /// ```swift
    /// let context = MaterialXCompileContext(uvSpace: "top-left")
    /// ```
    public init(
        uvSpace: String = "bottom-left",
        compileRegistry: [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)]? =
            nil,
        nodeLibrary: [String: MaterialXLibraryNode] = [:],
    ) {
        let helper: (@Sendable (Node) -> Node) =
            uvSpace == "top-left"
            ? { @Sendable node in node.materialXFlipUvYSpace() }
            : { @Sendable node in node.materialXIdentityUvSpace() }
        self.compileRegistry = compileRegistry ?? MaterialXNodeCompiler.makeRegistry()
        self.nodeLibrary = nodeLibrary
        self.mxToBottomLeftUvSpace = helper
        self.mxFromBottomLeftUvSpace = helper
        self.getTexcoordNode = { index in helper(UVNode(index)) }
        self.getGeomPropNode = { name in (name).materialXGeomPropNode(helper: helper) }
        self.mxTransformUv = { scale, offset, uvNode in uvNode.mul(scale).add(offset) }
        self.mxHextileCoord = { coord, rotation, rotationRange, scale, scaleRange, offset, offsetRange in
            coord.mxHextileCoord(
                rotation: rotation,
                rotationRange: rotationRange,
                scale: scale,
                scaleRange: scaleRange,
                offset: offset,
                offsetRange: offsetRange,
            )
        }
        self.mxHextileComputeBlendWeights = { luminanceWeights, tileWeights, falloff in
            luminanceWeights.mxHextileComputeBlendWeights(tileWeights: tileWeights, falloff: falloff)
        }
        self.invertConstantMatrixValues = { values, size in
            (values).materialXInvertConstantMatrixValues(size: size)
        }
        self.identityMat3Values = materialXIdentityMat3Values
        self.identityMat4Values = materialXIdentityMat4Values
    }

    /// Applies the registered color space function for a source and target color space.
    public func colorSpaceFunction(source: String?, target: String?) -> (@Sendable (Node) -> Node)? {
        guard let source, !source.isEmpty, let target, !target.isEmpty else { return nil }
        if "mx_\(source)_to_\(target)" == "mx_srgb_texture_to_lin_rec709" {
            return { node in (node).materialXApplySurfaceUnlitColorSpace() }
        }
        return nil
    }
}

/// Texture addressing modes for the U and V axes.
@ThreeMemberwiseInit
public struct MaterialXTextureAddressModes: Sendable, Equatable {
    /// The horizontal addressing mode.
    @ThreeInit(default: "periodic")
    public var u: String
    /// The vertical addressing mode.
    @ThreeInit(default: "periodic")
    public var v: String
}

// MARK: - Scope

/// The evaluation scope of one MaterialX node instance.
///
/// ```js
/// const scope = document.getScope( nodeX );
/// ```
///
/// ```swift
/// let scope = document.getScope(nodeX)
/// ```
public final class MaterialXScope {
    /// The node instance that owns the scope.
    public let instance: MaterialXNode
    /// The node definition of the instance.
    public let nodeDef: MaterialXNodeDef
    /// The implementation nodegraph.
    public let graph: MaterialXNode
    /// The enclosing scope.
    public let parent: MaterialXScope?
    /// Cached TSL nodes keyed by MaterialX node.
    public var nodes: [MaterialXNode: Node] = [:]
    /// Nested scopes keyed by node instance.
    public var childScopes: [MaterialXNode: MaterialXScope] = [:]

    /// Creates a scope.
    public init(
        instance: MaterialXNode,
        nodeDef: MaterialXNodeDef,
        graph: MaterialXNode,
        parent: MaterialXScope?,
    ) {
        self.instance = instance
        self.nodeDef = nodeDef
        self.graph = graph
        self.parent = parent
    }
}

// MARK: - Node

/// One MaterialX XML node in a parsed document.
///
/// ```js
/// const node = document.parseNode( nodeXML );
/// const color = node.getNode();
/// ```
///
/// ```swift
/// let node = document.parseNode(nodeXML)
/// let color = node.getNode()
/// ```
public final class MaterialXNode: Hashable {
    /// The document that owns the node.
    public let materialX: MaterialXDocument
    /// The source XML node.
    public let nodeXML: MaterialXXMLNode
    /// The document path of the node.
    public let nodePath: String
    /// The parent node.
    public weak var parent: MaterialXNode?
    /// The cached default TSL node.
    public var node: Node?
    /// Child nodes in document order.
    public var children: [MaterialXNode] = []
    private var cachedNodeDef: MaterialXNodeDef?
    private var nodeDefResolved = false

    /// Creates a MaterialX node.
    ///
    /// ```js
    /// const node = new MaterialXNode( document, nodeXML, 'materials' );
    /// ```
    ///
    /// ```swift
    /// let node = MaterialXNode(materialX: document, nodeXML: nodeXML, nodePath: "materials")
    /// ```
    public init(materialX: MaterialXDocument, nodeXML: MaterialXXMLNode, nodePath: String = "") {
        self.materialX = materialX
        self.nodeXML = nodeXML
        self.nodePath = ((nodeXML.getAttribute("name")) as String?).materialXNodePath(parentPath: nodePath)
    }

    /// Compares two nodes by object identity.
    public nonisolated static func == (lhs: MaterialXNode, rhs: MaterialXNode) -> Bool {
        lhs === rhs
    }

    /// Hashes the object identity of the node.
    public nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }

    /// The XML element name.
    public var element: String { nodeXML.element }

    /// The referenced nodegraph attribute.
    public var nodeGraph: String? { getAttribute("nodegraph") }

    /// The referenced node name attribute.
    public var nodeName: String? { getAttribute("nodename") }

    /// The interface input name attribute.
    public var interfaceName: String? { getAttribute("interfacename") }

    /// The output name attribute.
    public var output: String? { getAttribute("output") }

    /// The node name attribute.
    public var name: String? { getAttribute("name") }

    /// The node type attribute.
    public var type: String? { getAttribute("type") }

    /// The node value attribute.
    public var value: String? { getAttribute("value") }

    /// Returns the enclosing nodegraph, or `nil`.
    public func getNodeGraph() -> MaterialXNode? {
        var nodeX: MaterialXNode? = self
        while let current = nodeX {
            if current.element == "nodegraph" { return current }
            nodeX = current.parent
        }
        return nil
    }

    /// Returns the root document node.
    public func getRoot() -> MaterialXNode {
        var nodeX = self
        while let parent = nodeX.parent {
            nodeX = parent
        }
        return nodeX
    }

    /// The document path of the node this node references.
    public var referencePath: String? {
        var referencePath: String?
        if let nodeGraph, let output {
            referencePath = nodeGraph + "/" + output
        } else if nodeName != nil || interfaceName != nil {
            let graphNode = getNodeGraph()
            let scopedReference = nodeName ?? interfaceName
            if let graphNode, let scopedReference {
                referencePath = graphNode.nodePath + "/" + scopedReference
            } else if let nodeName {
                referencePath = nodeName
            }
        }
        return referencePath
    }

    /// Whether the node has a reference path.
    public var hasReference: Bool { referencePath != nil }

    /// Returns the referenced node, or `nil`.
    public func getReferencedNode() -> MaterialXNode? {
        if let nodeGraph {
            guard let graph = materialX.getMaterialXNode(nodeGraph) else { return nil }
            if let output {
                return graph.getChildByName(output)
            }
            return graph.children.first { $0.element == "output" }
        }
        guard let referencePath else { return nil }
        return materialX.getMaterialXNode(referencePath)
    }

    /// Whether the node is a constant input.
    public var isConst: Bool {
        element == "input" && value != nil && type != "filename"
    }

    /// The resolved node definition, or `nil` when the category is unknown.
    public var nodeDef: MaterialXNodeDef? {
        if !nodeDefResolved {
            nodeDefResolved = true
            cachedNodeDef = MaterialXNodeDefs.resolveNodeDef(
                nodeXML,
                documentNodeDefs: materialX.getDocumentNodeDefs(),
            )
        }
        return cachedNodeDef
    }

    /// Returns whether the node definition declares an output with the given name.
    public func hasDeclaredOutput(_ name: String?) -> Bool {
        guard let name, let nodeDef else { return false }
        return nodeDef.outputs[name] != nil
    }

    /// Returns the declared type of a node definition input.
    public func getNodeDefInputType(_ name: String) -> String? {
        nodeDef?.inputs[name]?.type
    }

    /// Returns the default node for a node definition input.
    public func getDefaultInputNode(_ name: String) -> Node? {
        guard let input = nodeDef?.inputs[name] else { return nil }
        if let geomprop = input.defaultgeomprop {
            return materialX.compileContext.getGeomPropNode(geomprop)
        }
        guard (input).materialXHasDefaultValue(), let value = input.value else { return nil }
        return ((input.type) as String?).materialXCreateValueNode(value: value)
    }

    /// Returns defaults for all node definition inputs that have constant values.
    public func getDefaultInputNodes() -> [String: Node] {
        var nodes: [String: Node] = [:]
        guard let nodeDef else { return nodes }
        for (name, input) in nodeDef.inputs {
            if input.defaultgeomprop != nil || !(input).materialXHasDefaultValue() { continue }
            nodes[name] = ((input.type) as String?).materialXCreateValueNode(value: input.value ?? "")
        }
        return nodes
    }

    /// Returns the color space conversion function for this texture.
    public func getColorSpaceNode() -> (@Sendable (Node) -> Node)? {
        var csSource = getValueInput().getAttribute("colorspace")
        if csSource == nil || csSource?.isEmpty == true {
            csSource = getAttribute("colorspace")
        }
        let csTarget = getRoot().getAttribute("colorspace")
        guard let csSource, !csSource.isEmpty, let csTarget, !csTarget.isEmpty else { return nil }
        return materialX.compileContext.colorSpaceFunction(source: csSource, target: csTarget)
    }

    /// Reports an unsupported node category.
    public func logUnsupportedNode() {
        materialX.log.add(
            MaterialXLogCodes.unsupportedNode,
            message: "Unsupported MaterialX node category \"\(element)\" on \"\(name ?? "")\".",
            nodeName: name,
        )
    }

    /// Returns the address mode for a texture input.
    public func getTextureAddressMode(_ inputName: String) -> String {
        if declaresInput(inputName) == false { return "periodic" }
        let rawNode = getNodeByName(inputName)
        let rawMode = ((rawNode) as Node?).materialXStringValue() ?? getChildByName(inputName)?.getValue()
        if let mode = MaterialXUtils.resolveTextureAddressMode(rawMode) {
            return mode
        }
        let description = rawMode ?? ""
        materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message:
                "Unsupported texture address mode \"\(description)\" on input \"\(inputName)\". Expected constant, clamp, periodic, or mirror.",
            nodeName: name,
        )
        return "periodic"
    }

    /// Returns the U and V texture address modes.
    public func getTextureAddressModes() -> MaterialXTextureAddressModes {
        MaterialXTextureAddressModes(
            u: getTextureAddressMode("uaddressmode"),
            v: getTextureAddressMode("vaddressmode"),
        )
    }

    /// Follows an interface name binding to its source input.
    public func getValueInput() -> MaterialXNode {
        guard interfaceName != nil else { return self }
        if let boundInput = materialX.getInterfaceInput(self) {
            return boundInput
        }
        return self
    }

    /// Loads the texture referenced by this input and returns its texture node.
    public func getTexture() -> TextureNode? {
        let valueInput = getValueInput()
        if valueInput.getValue() == "" { return nil }
        let filePrefix = valueInput.getRecursiveAttribute("fileprefix") ?? ""
        let sourceURI = filePrefix + (valueInput.value ?? "")
        let resolvedURI = materialX.resolveTextureURI(sourceURI)
        let svgTexture = (resolvedURI).materialXIsSvgURI()
        let textureSourceNode = parent ?? self
        let addressModes = textureSourceNode.getTextureAddressModes()
        let textureCacheKey = "\(resolvedURI)|\(addressModes.u)|\(addressModes.v)"
        if let cached = materialX.textureCache[textureCacheKey] {
            return cached
        }

        var loader: Loader = svgTexture ? materialX.imageLoader : materialX.textureLoader
        var textureURL = resolvedURI
        if !resolvedURI.isEmpty && !svgTexture {
            if let handler = materialX.manager.getHandler(resolvedURI) {
                loader = handler
                textureURL = LoaderUtils.resolveURL(resolvedURI, materialX.path)
            }
        }

        let textureNode = TextureNode(Texture())
        let wrapS = MaterialXUtils.TEXTURE_ADDRESS_MODE_WRAPPING[addressModes.u] ?? RepeatWrapping
        let wrapT = MaterialXUtils.TEXTURE_ADDRESS_MODE_WRAPPING[addressModes.v] ?? RepeatWrapping
        textureNode.texture?.wrapS = wrapS
        textureNode.texture?.wrapT = wrapT
        textureNode.texture?.flipY = false
        materialX.textureCache[textureCacheKey] = textureNode

        let nodeName = name
        let resolvedURICopy = resolvedURI
        nonisolated(unsafe) let materialX = materialX
        nonisolated(unsafe) let textureNodeRef = textureNode
        nonisolated(unsafe) let textureLoader = loader
        let wrapSValue = wrapS
        let wrapTValue = wrapT
        let pending = Task { @MainActor in
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                let completion = MaterialXLoadingCompletion(continuation)
                textureLoader.load(
                    textureURL,
                    { imageData in
                        nonisolated(unsafe) let payload = imageData
                        Task { @MainActor in
                            if let loadedTexture = payload as? Texture {
                                let cloned = loadedTexture.clone()
                                cloned.wrapS = wrapSValue
                                cloned.wrapT = wrapTValue
                                if !(loadedTexture is CompressedTexture) {
                                    cloned.flipY = !loadedTexture.flipY
                                }
                                textureNodeRef.texture = cloned
                                textureNodeRef.value = cloned
                            } else if let image = payload as? ImageSource {
                                textureNodeRef.texture?.image = image
                            }
                            textureNodeRef.texture?.needsUpdate = true
                            completion.complete()
                        }
                    },
                    nil,
                    { _ in
                        Task { @MainActor in
                            materialX.log.add(
                                MaterialXLogCodes.textureLoadFailed,
                                message: "Failed to load texture \"\(resolvedURICopy)\".",
                                nodeName: nodeName,
                            )
                            completion.complete()
                        }
                    },
                )
            }
        }
        materialX.pendingResources.append(pending)
        return textureNode
    }

    /// Returns a converter from a node to the given MaterialX type.
    public func getClassFromType(_ type: String?) -> (@Sendable (Node) -> Node)? {
        guard let type else { return nil }
        let convertTo: String
        switch type {
        case "integer": convertTo = "int"
        case "float": convertTo = "float"
        case "vector2": convertTo = "vec2"
        case "vector3": convertTo = "vec3"
        case "vector4", "color4": convertTo = "vec4"
        case "color3": convertTo = "color"
        case "matrix33": convertTo = "mat3"
        case "matrix44": convertTo = "mat4"
        case "boolean": return nil
        default: return nil
        }
        return { node in ConvertNode(node, convertTo: convertTo) }
    }

    /// Converts a node to a boolean node.
    public func toBooleanNode(_ node: Node) -> Node {
        (node).materialXToBooleanNode()
    }

    /// Builds the TSL node for this MaterialX node.
    ///
    /// ```js
    /// const node = nodeX.getNode( 'out' );
    /// ```
    ///
    /// ```swift
    /// let node = nodeX.getNode(out: "out")
    /// ```
    public func getNode(out: String? = nil) -> Node {
        let cacheDefaultOutput = out == nil
        if cacheDefaultOutput, let cachedNode = materialX.getCachedNode(self) {
            return cachedNode
        }

        var node: Node?
        var implemented = false

        if element == "separate2" || element == "separate3" || element == "separate4" {
            let inNode = getNodeByName("in") ?? ConstNode(float: 0)
            return (inNode).materialXElementNode(((out) as String?).materialXOutputChannel())
        }

        let type = type
        let channelRequested =
            element != "input" && ((out) as String?).materialXIsChannelOutput() && hasDeclaredOutput(out) == false

        if isConst {
            node = ((type) as String?).materialXCreateValueNode(value: getValue())
        } else if hasReference {
            var requestedOutput = out
            if element == "output", let output, out == nil { requestedOutput = output }
            if element == "input", nodeGraph != nil, self.output != nil {
                requestedOutput = nil
            }
            let interfaceNode = interfaceName != nil ? materialX.getInterfaceNode(self) : nil
            let referenceNode = interfaceNode == nil ? materialX.getMaterialXNode(referencePath ?? "") : nil
            if let interfaceNode {
                node = interfaceNode
            } else if let referenceNode {
                node = referenceNode.getNode(out: requestedOutput)
            } else {
                materialX.log.add(
                    MaterialXLogCodes.missingReference,
                    message: "Missing MaterialX reference \"\(referencePath ?? "")\" from \"\(name ?? "")\".",
                    nodeName: name,
                )
                node = ConstNode(float: 0)
            }
        } else if element == "input", let geomprop = getAttribute("defaultgeomprop") {
            node = materialX.compileContext.getGeomPropNode(geomprop)
        } else {
            let resolvedNode = materialX.nodeResolver?(self, out)
            implemented = resolvedNode == nil && materialX.getScope(self) != nil
            if let resolvedNode {
                node = resolvedNode
            } else if implemented {
                node = materialX.compileImplementation(self, out: channelRequested ? nil : out)
            } else {
                node = (self).materialXCompileNodeFromRegistry(out: out, context: materialX.compileContext)
            }
        }

        if node == nil {
            logUnsupportedNode()
            node = ConstNode(float: 0)
        }

        if channelRequested, let currentNode = node {
            node = (currentNode).materialXElementNode(((out) as String?).materialXOutputChannel())
        }

        let resolvedType = channelRequested ? "float" : type
        if resolvedType == "boolean", let currentNode = node {
            node = toBooleanNode(currentNode)
        } else if resolvedType == "string" {
            if let currentNode = node, ((currentNode) as Node?).materialXStringValue() != nil {
                node = currentNode
            } else {
                node = (getValue()).materialXCreateStringNode()
            }
        } else if let currentNode = node {
            if let nodeToTypeClass = getClassFromType(resolvedType) {
                node = nodeToTypeClass(currentNode)
            } else if let resolvedType, resolvedType != "multioutput" {
                materialX.log.add(
                    MaterialXLogCodes.invalidValue,
                    message: "Unexpected type \"\(resolvedType)\" on node \"\(name ?? "")\".",
                    nodeName: name,
                )
                node = ConstNode(float: 0)
            }
        }

        if let node {
            node.name = name ?? ""
        }
        if cacheDefaultOutput, let node {
            materialX.setCachedNode(self, node: node)
        }
        return node ?? ConstNode(float: 0)
    }

    /// Returns the first child node with the given name.
    public func getChildByName(_ name: String) -> MaterialXNode? {
        children.first { $0.name == name }
    }

    /// Returns the TSL nodes for all children keyed by input name.
    public func getNodes() -> [String: Node?] {
        var nodes: [String: Node?] = [:]
        for input in children {
            nodes[input.name ?? ""] = input.getNode(out: input.output)
        }
        return nodes
    }

    /// Returns the input types of all children keyed by input name.
    public func getInputTypes() -> [String: String?] {
        var types: [String: String?] = [:]
        for input in children {
            types[input.name ?? ""] = input.type
        }
        return types
    }

    /// Returns whether this node declares an input with the given name.
    public func declaresInput(_ name: String) -> Bool {
        getChildByName(name) != nil || nodeDef == nil || nodeDef?.inputs[name] != nil
    }

    /// Returns the TSL node for an input by name.
    public func getNodeByName(_ name: String) -> Node? {
        if let child = getChildByName(name) {
            return child.getNode(out: child.output)
        }
        if declaresInput(name) == false {
            materialX.log.add(
                MaterialXLogCodes.unknownInput,
                message:
                    "\"\(element)\" reads input \"\(name)\", which nodedef \"\(nodeDef?.name ?? "")\" does not declare. Using fallback 0.",
                nodeName: name,
            )
            return ConstNode(float: 0)
        }
        return getDefaultInputNode(name)
    }

    /// Returns input nodes in the requested order.
    public func getNodesByNames(_ names: String...) -> [Node?] {
        names.map { getNodeByName($0) }
    }

    /// Returns input nodes for an array of names.
    public func getNodesByNames(_ names: [String]) -> [Node?] {
        names.map { getNodeByName($0) }
    }

    /// Returns the trimmed value attribute.
    public func getValue() -> String {
        (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Returns the value attribute parsed as a vector.
    public func getVector() -> [Float] {
        (getValue()).materialXParseValueVector()
    }

    /// Returns an attribute value by name.
    public func getAttribute(_ name: String) -> String? {
        let value = nodeXML.getAttribute(name)
        if value == nil && element == "materialx" && name == "colorspace" {
            return materialXDefaultDocumentColorSpace
        }
        return value
    }

    /// Returns an attribute value from this node or its ancestors.
    public func getRecursiveAttribute(_ name: String) -> String? {
        if let attribute = nodeXML.getAttribute(name) {
            return attribute
        }
        return parent?.getRecursiveAttribute(name)
    }

    /// Applies this node as a surface or shader input to a material.
    public func setMaterial(_ material: NodeMaterial, out: String? = nil) {
        if element == "input" || element == "output" {
            if let shader = getReferencedNode() {
                shader.setMaterial(material, out: nodeGraph != nil ? nil : (output ?? out))
            }
            return
        }
        if materialX.setImplementationMaterial(self, material: material, out: out) {
            return
        }
        if (self).materialXApplySurfaceMapping(to: material) {
            return
        }
        logUnsupportedNode()
    }

    /// Builds a basic material from a standalone nodegraph.
    public func toNodeGraphMaterial() -> MeshBasicNodeMaterial {
        let material = MeshBasicNodeMaterial()
        material.name = name ?? ""
        for nodeX in children.reversed() where nodeX.name == "out" {
            material.colorNode = nodeX.getNode()
            break
        }
        return material
    }

    /// Resolves the surface shader node through reference and implementation chains.
    public func resolveSurfaceShaderNode(_ nodeX: MaterialXNode?) -> MaterialXNode? {
        var visited: Set<ObjectIdentifier> = []
        var shader = nodeX
        var out: String?
        while let current = shader, current.element == "input" || current.element == "output" {
            let identifier = ObjectIdentifier(current)
            if visited.contains(identifier) { return nil }
            visited.insert(identifier)
            out = current.nodeGraph != nil ? nil : current.output
            shader = current.getReferencedNode()
        }
        guard let shader else { return nil }
        return materialX.resolveImplementationShader(shader, out: out)
    }

    /// Builds a surface material for a surfacematerial node.
    public func toSurfaceMaterial() -> NodeMaterial {
        let surfaceShader = resolveSurfaceShaderNode(getChildByName("surfaceshader"))
        let material: NodeMaterial =
            surfaceShader?.nodeDef?.name == "ND_surface_unlit"
            ? MeshBasicNodeMaterial()
            : NodeMaterial()
        material.name = name ?? ""

        for nodeX in children {
            if nodeX.name == "backsurfaceshader" {
                if nodeX.hasReference || nodeX.nodeGraph != nil {
                    materialX.log.add(
                        MaterialXLogCodes.ignoredSurfaceInput,
                        message:
                            "surfacematerial input \"backsurfaceshader\" is currently ignored in MaterialX translation.",
                        nodeName: name,
                    )
                }
                continue
            }
            let shaderProperties = resolveSurfaceShaderNode(nodeX)
            if shaderProperties == nil {
                materialX.log.add(
                    MaterialXLogCodes.missingReference,
                    message:
                        "Missing MaterialX reference \"\(nodeX.referencePath ?? nodeX.nodeName ?? "(unknown)")\" from \"\(nodeX.name ?? "")\".",
                    nodeName: nodeX.name,
                )
                continue
            }
            nodeX.setMaterial(material)
        }
        return material
    }

    /// Builds materials for all surfacematerial children or standalone nodegraphs.
    public func toMaterials(materialName: String? = nil) -> [String: NodeMaterial] {
        var materials: [String: NodeMaterial] = [:]
        let surfaceMaterials = children.filter { $0.element == "surfacematerial" }
        var selectedSurfaceMaterials = surfaceMaterials
        if let materialName, !materialName.isEmpty {
            selectedSurfaceMaterials = surfaceMaterials.filter { $0.name == materialName }
            if selectedSurfaceMaterials.isEmpty {
                materialX.log.add(
                    MaterialXLogCodes.missingMaterial,
                    message: "Could not find surfacematerial named \"\(materialName)\".",
                )
            }
        }
        for nodeX in selectedSurfaceMaterials {
            let material = nodeX.toSurfaceMaterial()
            materials[material.name] = material
        }
        if materials.isEmpty {
            for nodeX in children {
                if nodeX.element == "nodegraph",
                    nodeX.getAttribute("nodedef") == nil,
                    materialX.implementationGraphNodes.contains(nodeX) == false
                {
                    let material = nodeX.toNodeGraphMaterial()
                    materials[material.name] = material
                }
            }
        }
        return materials
    }

    /// Adds a child node.
    public func add(_ materialXNode: MaterialXNode) {
        materialXNode.parent = self
        children.append(materialXNode)
    }
}

/// Builds a matrix node from column nodes.
private final class MaterialXMatrixConstructorNode: Node {
    private let columns: [Node]
    private let size: Int

    init(columns: [Node], size: Int) {
        self.columns = columns
        self.size = size
        super.init(size == 3 ? "mat3" : "mat4")
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String { size == 3 ? "mat3" : "mat4" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let columnType = size == 3 ? "vec3" : "vec4"
        let matrixType = size == 3 ? "float3x3" : "float4x4"
        let args = columns.map { builder.build($0, columnType) }
        return "\(matrixType)(\(args.joined(separator: ", ")))"
    }
}

/// Converts a mat4 node to a mat3 node by taking its upper-left three columns.
private final class MaterialXMatrix3FromMatrix4Node: Node {
    private let matrix: Node

    init(_ matrix: Node) {
        self.matrix = matrix
        super.init("mat3")
    }

    override func childNodes() -> [Node] { [matrix] }

    override func getNodeType(_ builder: NodeBuilder) -> String { "mat3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet = builder.build(matrix, "mat4")
        return "float3x3((\(snippet))[0].xyz, (\(snippet))[1].xyz, (\(snippet))[2].xyz)"
    }
}
@ThreeMemberwiseInit

// MARK: - Parse options and result

/// Options used while parsing a MaterialX document.
public struct MaterialXParseOptions {
    /// Validates node interfaces before translation.
    @ThreeInit(default: nil)
    public var interfaceValidator: ((MaterialXXMLNode, MaterialXLog) -> Void)?
    /// Builds TSL nodes for MaterialX nodes before the built-in library.
    @ThreeInit(default: nil)
    public var nodeResolver: ((MaterialXNode, String?) -> Node?)?
}
@ThreeMemberwiseInit

/// The result of parsing a MaterialX document.
public struct MaterialXParseResult {
    /// Materials keyed by material name.
    @ThreeInit(default: [:])
    public var materials: [String: NodeMaterial]
    /// All diagnostic log entries.
    @ThreeInit(default: [])
    public var log: [MaterialXLogEntry]
    /// Error log entries.
    @ThreeInit(default: [])
    public var errors: [MaterialXLogEntry]
    /// Warning log entries.
    @ThreeInit(default: [])
    public var warnings: [MaterialXLogEntry]
}

// MARK: - Node tree building

extension MaterialXXMLNode {
    fileprivate func materialXBuildNodeTree(materialX: MaterialXDocument, parentPath: String = "") -> MaterialXNode {
        let materialXNode = MaterialXNode(materialX: materialX, nodeXML: self, nodePath: parentPath)
        if !materialXNode.nodePath.isEmpty {
            materialX.addMaterialXNode(materialXNode)
        }
        for childNodeXML in self.children {
            let childNode = (childNodeXML).materialXBuildNodeTree(
                materialX: materialX,
                parentPath: materialXNode.nodePath,
            )
            materialXNode.add(childNode)
        }
        return materialXNode
    }
}

// MARK: - Document

/// The parsed MaterialX document graph and its translation state.
///
/// ```js
/// const document = new MaterialXDocument( manager, path, log, null, 'bottom-left' );
/// const result = document.parse( text );
/// ```
///
/// ```swift
/// let document = MaterialXDocument(manager: manager, path: path, log: log)
/// let result = try document.parse(text)
/// ```
public final class MaterialXDocument {
    /// The loading manager used for textures.
    public let manager: LoadingManager
    /// The base resource path.
    public let path: String
    /// The diagnostic log.
    public let log: MaterialXLog
    /// Resolves texture URIs through an archive.
    public var archiveResolver: ((String) -> String?)?
    /// The UV space used by the document textures.
    public let uvSpace: String
    /// Parsed nodes keyed by document path.
    public var nodesXLib: [String: MaterialXNode] = [:]
    /// The image loader for SVG textures.
    public let imageLoader: ImageLoader
    /// The bitmap loader for regular textures.
    public let textureLoader: ImageBitmapLoader
    /// Cached texture nodes keyed by URI and address modes.
    public var textureCache: [String: TextureNode] = [:]
    /// Pending texture loading tasks.
    public var pendingResources: [Task<Void, Never>] = []
    /// Host node resolver.
    public var nodeResolver: ((MaterialXNode, String?) -> Node?)?
    /// Cached document node definitions.
    public var documentNodeDefs: [String: MaterialXNodeDef]?
    /// Implementation nodegraphs keyed by node definition name.
    public var implementationGraphs: [String: MaterialXNode] = [:]
    /// Nodegraphs that implement document node definitions.
    public var implementationGraphNodes: Set<MaterialXNode> = []
    /// The active evaluation scope.
    public var scope: MaterialXScope?
    /// Root evaluation scopes keyed by node instance.
    public var rootScopes: [MaterialXNode: MaterialXScope] = [:]
    /// The shared node compilation context.
    public let compileContext: MaterialXCompileContext

    /// Creates a MaterialX document.
    ///
    /// ```js
    /// const document = new MaterialXDocument( manager, 'textures/', log );
    /// ```
    ///
    /// ```swift
    /// let document = MaterialXDocument(manager: manager, path: "textures/", log: log)
    /// ```
    public init(
        manager: LoadingManager? = nil,
        path: String = "",
        log: MaterialXLog = MaterialXLog(),
        archiveResolver: ((String) -> String?)? = nil,
        uvSpace: String = "bottom-left",
    ) {
        let resolvedManager = manager ?? LoadingManager.default
        self.manager = resolvedManager
        self.path = path
        self.log = log
        self.archiveResolver = archiveResolver

        let normalizedUvSpace: String
        if uvSpace == "bottom-left" || uvSpace == "top-left" {
            normalizedUvSpace = uvSpace
        } else {
            log.add(
                MaterialXLogCodes.invalidValue,
                message: "Unsupported MaterialX uvSpace \"\(uvSpace)\". Expected \"bottom-left\" or \"top-left\".",
            )
            normalizedUvSpace = "bottom-left"
        }
        self.uvSpace = normalizedUvSpace

        let imageLoader = ImageLoader(resolvedManager)
        imageLoader.setPath(path)
        self.imageLoader = imageLoader
        let textureLoader = ImageBitmapLoader(resolvedManager)
        textureLoader.setOptions(ImageBitmapOptions(imageOrientation: ImageOrientation.none))
        textureLoader.setPath(path)
        self.textureLoader = textureLoader
        self.compileContext = MaterialXCompileContext(uvSpace: normalizedUvSpace)
    }

    /// Resolves a texture URI through the archive resolver when one exists.
    public func resolveTextureURI(_ uri: String) -> String {
        if let archiveResolver, let archiveURI = archiveResolver(uri), !archiveURI.isEmpty {
            return archiveURI
        }
        return uri
    }

    /// Indexes implementation nodegraphs declared in the document.
    public func indexImplementations(_ rootNode: MaterialXNode) {
        for nodeX in rootNode.children {
            let nodeDefName = nodeX.getAttribute("nodedef")
            let graphName = nodeX.element == "implementation" ? nodeX.getAttribute("nodegraph") : nil
            let graph: MaterialXNode?
            if nodeX.element == "nodegraph" && nodeDefName != nil {
                graph = nodeX
            } else if let graphName {
                graph = getMaterialXNode(graphName)
            } else {
                graph = nil
            }
            guard let graph else { continue }
            implementationGraphNodes.insert(graph)
            let key = nodeDefName ?? ""
            if implementationGraphs[key] == nil {
                implementationGraphs[key] = graph
            }
        }
    }

    /// Returns the evaluation scope for a node instance.
    public func getScope(_ materialXNode: MaterialXNode) -> MaterialXScope? {
        guard let nodeDef = materialXNode.nodeDef, let graph = implementationGraphs[nodeDef.name] else {
            return nil
        }
        var parentScope = scope
        while let parent = parentScope {
            if parent.graph === graph {
                log.add(
                    MaterialXLogCodes.invalidValue,
                    message: "The nodegraph of \"\(materialXNode.element)\" uses the node it implements.",
                    nodeName: materialXNode.name,
                )
                return nil
            }
            parentScope = parent.parent
        }

        let scopes = scope?.childScopes
        if var scopes {
            if let existing = scopes[materialXNode] {
                return existing
            }
            let newScope = MaterialXScope(
                instance: materialXNode,
                nodeDef: nodeDef,
                graph: graph,
                parent: scope,
            )
            scopes[materialXNode] = newScope
            // Dictionaries are value types. Store the updated dictionary back into the parent.
            if let currentScope = scope {
                currentScope.childScopes = scopes
            } else {
                rootScopes = scopes
            }
            return newScope
        }

        if let existing = rootScopes[materialXNode] {
            return existing
        }
        let newScope = MaterialXScope(
            instance: materialXNode,
            nodeDef: nodeDef,
            graph: graph,
            parent: nil,
        )
        rootScopes[materialXNode] = newScope
        return newScope
    }

    /// Runs a callback with the given evaluation scope active.
    public func withScope<T>(_ scope: MaterialXScope?, _ callback: () -> T) -> T {
        let previous = self.scope
        self.scope = scope
        defer { self.scope = previous }
        return callback()
    }

    /// Returns whether a node belongs to the active implementation graph.
    public func isInScope(_ materialXNode: MaterialXNode) -> Bool {
        guard let scope else { return false }
        var parent = materialXNode.parent
        while let current = parent {
            if current === scope.graph { return true }
            parent = current.parent
        }
        return false
    }

    /// Returns the cached TSL node for a MaterialX node.
    public func getCachedNode(_ materialXNode: MaterialXNode) -> Node? {
        if isInScope(materialXNode), let scope {
            return scope.nodes[materialXNode]
        }
        return materialXNode.node
    }

    /// Sets the cached TSL node for a MaterialX node.
    public func setCachedNode(_ materialXNode: MaterialXNode, node: Node) {
        if isInScope(materialXNode), let scope {
            scope.nodes[materialXNode] = node
        } else {
            materialXNode.node = node
        }
    }

    /// Returns the graph output node for an output selector.
    public func getGraphOutput(scope: MaterialXScope, out: String?) -> MaterialXNode? {
        let name = out ?? outputNamesInDeclarationOrder(scope.nodeDef).first
        guard let name else { return nil }
        return scope.graph.children.first { $0.element == "output" && $0.name == name }
    }

    private func outputNamesInDeclarationOrder(_ nodeDef: MaterialXNodeDef) -> [String] {
        if let definitionNode = getMaterialXNode(nodeDef.name) {
            var names: [String] = []
            if let type = definitionNode.type, type != "multioutput" {
                names.append("out")
            }
            for child in definitionNode.children where child.element == "output" {
                if let name = child.name, !names.contains(name) {
                    names.append(name)
                }
            }
            if !names.isEmpty {
                return names
            }
        }
        return Array(nodeDef.outputs.keys)
    }

    /// Compiles an implementation nodegraph for a node instance.
    public func compileImplementation(_ materialXNode: MaterialXNode, out: String?) -> Node? {
        guard let scope = getScope(materialXNode) else { return nil }
        guard let output = getGraphOutput(scope: scope, out: out) else {
            log.add(
                MaterialXLogCodes.missingReference,
                message: "Missing output \"\(out ?? "out")\" in the nodegraph of \"\(materialXNode.name ?? "")\".",
                nodeName: materialXNode.name,
            )
            return ConstNode(float: 0)
        }
        return withScope(scope) { output.getNode() }
    }

    /// Applies an implementation graph shader to a material.
    public func setImplementationMaterial(
        _ materialXNode: MaterialXNode,
        material: NodeMaterial,
        out: String? = nil,
    ) -> Bool {
        guard let scope = getScope(materialXNode) else { return false }
        let output = getGraphOutput(scope: scope, out: out)
        var shaderNode: MaterialXNode?
        if let output, output.hasReference, let referencePath = output.referencePath {
            shaderNode = getMaterialXNode(referencePath)
        }
        guard let shaderNode else {
            log.add(
                MaterialXLogCodes.missingReference,
                message:
                    "Missing shader output \"\(out ?? "out")\" in the nodegraph of \"\(materialXNode.name ?? "")\".",
                nodeName: materialXNode.name,
            )
            return true
        }
        withScope(scope) {
            shaderNode.setMaterial(material, out: output?.output)
        }
        return true
    }

    /// Resolves the surface shader node of an implementation graph.
    public func resolveImplementationShader(_ materialXNode: MaterialXNode, out: String? = nil) -> MaterialXNode? {
        guard let scope = getScope(materialXNode) else { return materialXNode }
        let output = getGraphOutput(scope: scope, out: out)
        return withScope(scope) {
            materialXNode.resolveSurfaceShaderNode(output)
        }
    }

    /// Resolves an interface name to the node instance input.
    public func getInterfaceInput(_ materialXNode: MaterialXNode) -> MaterialXNode? {
        if isInScope(materialXNode) == false {
            let graphInput = getMaterialXNode(materialXNode.referencePath ?? "")
            if let graphInput, graphInput !== materialXNode {
                return graphInput
            }
            return nil
        }
        guard let scope, let name = materialXNode.interfaceName else { return nil }
        if let input = scope.instance.getChildByName(name) {
            return withScope(scope.parent) {
                input.getValueInput()
            }
        }
        let declaration = getMaterialXNode(scope.nodeDef.name)
        return declaration?.getChildByName(name)
    }

    /// Resolves an interface name to the node instance input node.
    public func getInterfaceNode(_ materialXNode: MaterialXNode) -> Node? {
        if isInScope(materialXNode) == false { return nil }
        guard let scope, let name = materialXNode.interfaceName else { return nil }
        if let input = scope.instance.getChildByName(name) {
            return withScope(scope.parent) {
                input.getNode(out: input.output)
            }
        }
        return withScope(nil) {
            scope.instance.getDefaultInputNode(name)
        }
    }

    /// Waits for all pending texture resources.
    ///
    /// ```js
    /// await document.waitForResources();
    /// ```
    ///
    /// ```swift
    /// await document.waitForResources()
    /// ```
    public func waitForResources() async {
        let tasks = pendingResources
        for task in tasks {
            await task.value
        }
    }

    /// Registers a MaterialX node in the document node map.
    public func addMaterialXNode(_ materialXNode: MaterialXNode) {
        nodesXLib[materialXNode.nodePath] = materialXNode
    }

    /// Returns a parsed node by path components.
    public func getMaterialXNode(_ names: String...) -> MaterialXNode? {
        getMaterialXNode(names)
    }

    /// Returns a parsed node by path components.
    public func getMaterialXNode(_ names: [String]) -> MaterialXNode? {
        nodesXLib[names.joined(separator: "/")]
    }

    /// Converts document node definitions to the standard library registry format.
    public func getDocumentNodeDefs() -> [String: MaterialXNodeDef] {
        if let documentNodeDefs { return documentNodeDefs }
        var nodeDefs: [String: MaterialXNodeDef] = [:]
        for nodeX in nodesXLib.values where nodeX.element == "nodedef" {
            guard let name = nodeX.name else { continue }
            let node = nodeX.getAttribute("node") ?? ""
            let version = nodeX.getAttribute("version")
            let isDefault = nodeX.getAttribute("isdefaultversion") == "true"
            var inputs: [String: MaterialXNodeDefInput] = [:]
            var outputs: [String: String] = [:]
            if let outputType = nodeX.type, outputType != "multioutput" {
                outputs["out"] = outputType
            }
            for child in nodeX.children {
                if child.element == "output" {
                    if let outputName = child.name {
                        outputs[outputName] = child.type ?? ""
                    }
                } else if child.element == "input" {
                    let input = MaterialXNodeDefInput(
                        type: child.type ?? "",
                        value: child.value,
                        defaultgeomprop: {
                            let geomprop = child.getAttribute("defaultgeomprop")
                            return geomprop?.isEmpty == true ? nil : geomprop
                        }(),
                    )
                    inputs[child.name ?? ""] = input
                }
            }
            nodeDefs[name] = MaterialXNodeDef(
                name: name,
                node: node,
                version: version,
                isdefaultversion: isDefault,
                inputs: inputs,
                outputs: outputs,
            )
        }
        documentNodeDefs = nodeDefs
        return nodeDefs
    }

    /// Parses an XML node and its descendants into a MaterialX node tree.
    public func parseNode(_ nodeXML: MaterialXXMLNode, nodePath: String = "") -> MaterialXNode {
        (nodeXML).materialXBuildNodeTree(materialX: self, parentPath: nodePath)
    }

    /// Parses XML text into a MaterialX node tree.
    private func materialXParseText(_ text: String) throws -> MaterialXNode {
        let xmlRoot = try (text).parseMaterialXText(
            createNode: { childNodeXML, childNodePath in
                MaterialXXMLNode(
                    element: childNodeXML.element,
                    attributes: childNodeXML.attributes,
                    nodePath: ((childNodeXML.getAttribute("name")) as String?).materialXNodePath(
                        parentPath: childNodePath
                    ),
                )
            },
            addNode: { _ in },
        )
        return (xmlRoot).materialXBuildNodeTree(materialX: self, parentPath: "")
    }

    /// Parses a MaterialX document and returns its materials and diagnostics.
    ///
    /// ```js
    /// const { materials, log, errors, warnings } = document.parse( text );
    /// ```
    ///
    /// ```swift
    /// let result = try document.parse(text)
    /// let materials = result.materials
    /// ```
    public func parse(
        _ text: String,
        materialName: String? = nil,
        options: MaterialXParseOptions = MaterialXParseOptions(),
    ) throws -> MaterialXParseResult {
        nodeResolver = options.nodeResolver
        documentNodeDefs = nil

        let rootNode = try materialXParseText(text)

        indexImplementations(rootNode)

        if let interfaceValidator = options.interfaceValidator {
            interfaceValidator(rootNode.nodeXML, log)
        }

        let materials = rootNode.toMaterials(materialName: materialName)
        return MaterialXParseResult(
            materials: materials,
            log: log.entries,
            errors: log.errors,
            warnings: log.warnings,
        )
    }
}

// MARK: - Texture loading support
private final class MaterialXLoadingCompletion {
    private var continuation: CheckedContinuation<Void, Never>?

    init(_ continuation: CheckedContinuation<Void, Never>) {
        self.continuation = continuation
    }

    func complete() {
        continuation?.resume()
        continuation = nil
    }
}

// MARK: - Node compilation

extension MaterialXNode {
    fileprivate func materialXCompileNodeFromRegistry(out: String?, context: MaterialXCompileContext) -> Node? {
        if let handler = context.compileRegistry[self.element] {
            return handler(self, out, context)
        }
        if let conditional = MaterialXNodeCompiler.compileBooleanConditional(self) {
            return conditional
        }
        return MaterialXNodeCompiler.compileLibrary(self, out: out, context: context)
    }
}
private enum MaterialXNodeCompiler {
    static let supportedCategories: [String] = [
        "constant", "convert", "add", "subtract", "multiply", "divide", "modulo",
        "power", "atan2", "abs", "absval", "sign", "floor", "ceil", "round", "trunc",
        "fract", "sin", "cos", "tan", "asin", "acos", "sqrt", "ln", "log", "exp",
        "min", "max", "clamp", "mix", "invert", "normalize", "magnitude", "dot",
        "dotproduct", "crossproduct", "distance", "safepower", "contrast", "saturate",
        "extract", "combine2", "combine3", "combine4", "ifgreater", "ifgreatereq",
        "ifequal", "and", "logical_and", "or", "logical_or", "xor", "logical_xor",
        "not", "logical_not", "remap", "range", "smoothstep", "luminance",
        "texcoord", "position", "normal", "normalmap", "image", "tiledimage",
        "triplanarprojection", "viewdirection", "transformmatrix", "invertmatrix",
        "creatematrix", "transpose", "determinant", "transformnormal", "transformvector",
        "transformpoint", "facingratio", "circle", "checkerboard",
        "hextiledimage", "hextilednormalmap",
    ]

    static func makeRegistry() -> [String: (
        @Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?
    )] {
        var registry: [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)] = [:]
        let handler: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?) = {
            nodeX,
            out,
            context in
            MaterialXNodeCompiler.compile(nodeX, out: out, context: context)
        }
        for category in supportedCategories {
            registry[category] = handler
        }
        return registry
    }

    static func compileBooleanConditional(_ nodeX: MaterialXNode) -> Node? {
        guard nodeX.type == "boolean" else { return nil }
        guard nodeX.element == "ifgreater" || nodeX.element == "ifgreatereq" || nodeX.element == "ifequal" else {
            return nil
        }
        let value1 = required(nodeX, "value1")
        let value2 = required(nodeX, "value2")
        if nodeX.element == "ifgreater" { return value1.greaterThan(value2) }
        if nodeX.element == "ifgreatereq" { return value1.greaterThanEqual(value2) }
        return value1.equal(value2)
    }

    static func compileLibrary(
        _ nodeX: MaterialXNode,
        out: String?,
        context: MaterialXCompileContext,
    ) -> Node? {
        guard let element = context.nodeLibrary[nodeX.element] else { return nil }
        var args: [Node] = []
        for name in element.params {
            if let value = nodeX.getNodeByName(name) {
                args.append(value)
            } else {
                nodeX.materialX.log.add(
                    MaterialXLogCodes.invalidValue,
                    message:
                        "Missing input \"\(name)\" for node \"\(nodeX.name ?? nodeX.element)\" (\(nodeX.element)) and no nodedef default. Using fallback 0.",
                    nodeName: nodeX.name,
                )
                args.append(ConstNode(float: 0))
            }
        }
        return element.nodeFunc(args, element.usesNode ? nodeX : nil)
    }

    static func required(_ nodeX: MaterialXNode, _ name: String) -> Node {
        if let node = nodeX.getNodeByName(name) { return node }
        nodeX.materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message:
                "Missing input \"\(name)\" for node \"\(nodeX.name ?? nodeX.element)\" (\(nodeX.element)) and no nodedef default. Using fallback 0.",
            nodeName: nodeX.name,
        )
        return ConstNode(float: 0)
    }

    static func required(_ nodeX: MaterialXNode, _ names: String...) -> [Node] {
        names.map { required(nodeX, $0) }
    }

    static func compile(_ nodeX: MaterialXNode, out: String?, context: MaterialXCompileContext) -> Node? {
        switch nodeX.element {
        case "constant":
            return nodeX.getNodeByName("value")
        case "convert":
            return compileConvert(nodeX)
        case "add":
            let values = required(nodeX, "in1", "in2")
            return values[0].add(values[1])
        case "subtract":
            let values = required(nodeX, "in1", "in2")
            return values[0].sub(values[1])
        case "multiply":
            let values = required(nodeX, "in1", "in2")
            return values[0].mul(values[1])
        case "divide":
            let values = required(nodeX, "in1", "in2")
            return values[0].div(values[1])
        case "modulo":
            let values = required(nodeX, "in1", "in2")
            return values[0].sub(values[1].mul(values[0].div(values[1]).floor()))
        case "power":
            let values = required(nodeX, "in1", "in2")
            return values[0].pow(values[1])
        case "atan2":
            let values = required(nodeX, "iny", "inx")
            return values[0].atan(values[1])
        case "abs", "absval":
            return required(nodeX, "in").abs()
        case "sign":
            return required(nodeX, "in").sign()
        case "floor":
            return required(nodeX, "in").floor()
        case "ceil":
            return required(nodeX, "in").ceil()
        case "round":
            return required(nodeX, "in").round()
        case "trunc":
            return required(nodeX, "in").trunc()
        case "fract":
            return required(nodeX, "in").fract()
        case "sin":
            return required(nodeX, "in").sin()
        case "cos":
            return required(nodeX, "in").cos()
        case "tan":
            return required(nodeX, "in").tan()
        case "asin":
            return required(nodeX, "in").asin()
        case "acos":
            return required(nodeX, "in").acos()
        case "sqrt":
            return required(nodeX, "in").sqrt()
        case "ln", "log":
            return required(nodeX, "in").log()
        case "exp":
            return required(nodeX, "in").exp()
        case "min":
            let values = required(nodeX, "in1", "in2")
            return values[0].min(values[1])
        case "max":
            let values = required(nodeX, "in1", "in2")
            return values[0].max(values[1])
        case "clamp":
            let values = required(nodeX, "in", "low", "high")
            return values[0].max(values[1]).min(values[2])
        case "mix":
            let values = required(nodeX, "bg", "fg", "mix")
            return values[0].mix(values[1], values[2])
        case "invert":
            let values = required(nodeX, "in", "amount")
            return values[1].sub(values[0])
        case "normalize":
            let input = required(nodeX, "in")
            let zeroNode = ((nodeX.type) as String?).materialXZeroNodeForType()
            let lengthSquared = input.dot(input)
            let safeLengthSquared = lengthSquared.max(ConstNode(float: 1e-8))
            let normalized = input.mul(ConstNode(float: 1).div(safeLengthSquared.sqrt()))
            return lengthSquared.abs().lessThan(ConstNode(float: 1e-8)).select(zeroNode, normalized)
        case "magnitude":
            return required(nodeX, "in").length()
        case "dot":
            return required(nodeX, "in")
        case "dotproduct":
            let values = required(nodeX, "in1", "in2")
            return values[0].dot(values[1])
        case "crossproduct":
            let values = required(nodeX, "in1", "in2")
            return values[0].cross(values[1])
        case "distance":
            let values = required(nodeX, "in1", "in2")
            return values[0].distance(values[1])
        case "safepower":
            let values = required(nodeX, "in1", "in2")
            return values[0].abs().pow(values[1]).mul(values[0].sign())
        case "contrast":
            let values = required(nodeX, "in", "amount", "pivot")
            return values[0].sub(values[2]).mul(values[1]).add(values[2])
        case "saturate":
            let values = required(nodeX, "in", "amount")
            let input = values[0].vec3()
            let luminance = input.dot(Vector3Node(0.2126, 0.7152, 0.0722))
            return luminance.vec3().mix(input, values[1])
        case "extract":
            let input = required(nodeX, "in")
            let index = ((nodeX.getNodeByName("index")) as Node?).materialXGetConstInt() ?? 0
            return (input).materialXElementNode(index)
        case "combine2":
            let values = required(nodeX, "in1", "in2")
            return values[0].vec2(values[1])
        case "combine3":
            let values = required(nodeX, "in1", "in2", "in3")
            return values[0].vec3(values[1], values[2])
        case "combine4":
            let values = required(nodeX, "in1", "in2", "in3", "in4")
            return values[0].vec4(values[1], values[2], values[3])
        case "ifgreater", "ifgreatereq", "ifequal":
            if let conditional = compileBooleanConditional(nodeX) {
                return conditional
            }
            let value1 = required(nodeX, "value1")
            let value2 = required(nodeX, "value2")
            let in1 = required(nodeX, "in1")
            let in2 = required(nodeX, "in2")
            let condition: Node
            if nodeX.element == "ifgreater" {
                condition = value1.greaterThan(value2)
            } else if nodeX.element == "ifgreatereq" {
                condition = value1.greaterThanEqual(value2)
            } else {
                condition = value1.equal(value2)
            }
            return condition.select(in1, in2)
        case "and", "logical_and":
            let values = required(nodeX, "in1", "in2")
            return nodeX.toBooleanNode(values[0]).and(nodeX.toBooleanNode(values[1]))
        case "or", "logical_or":
            let values = required(nodeX, "in1", "in2")
            return nodeX.toBooleanNode(values[0]).or(nodeX.toBooleanNode(values[1]))
        case "xor", "logical_xor":
            let values = required(nodeX, "in1", "in2")
            return nodeX.toBooleanNode(values[0]).xor(nodeX.toBooleanNode(values[1]))
        case "not", "logical_not":
            return nodeX.toBooleanNode(required(nodeX, "in")).not()
        case "remap":
            return compileRemap(nodeX)
        case "range":
            return compileRange(nodeX)
        case "smoothstep":
            return compileSmoothStep(nodeX)
        case "luminance":
            let input = required(nodeX, "in")
            let coefficients = required(nodeX, "lumacoeffs")
            return input.dot(coefficients)
        case "texcoord":
            let indexNode = nodeX.getChildByName("index")
            let index = indexNode.flatMap { Int($0.getValue()) } ?? 0
            return context.getTexcoordNode(index)
        case "position":
            return compileSpaceInput(nodeX, objectNode: PositionNode(.local), worldNode: PositionNode(.world))
        case "normal":
            return compileSpaceInput(nodeX, objectNode: NormalNode(.local), worldNode: NormalNode(.world)).normalize()
        case "normalmap":
            return compileNormalMap(nodeX)
        case "image":
            return compileImageLike(nodeX, context: context)
        case "tiledimage":
            return compileTiledImage(nodeX, context: context)
        case "triplanarprojection":
            return compileTriplanarProjection(nodeX, context: context)
        case "hextiledimage", "hextilednormalmap":
            return compileHexTiledTexture(nodeX, context: context, category: nodeX.element)
        case "viewdirection":
            let space = ((nodeX.getNodeByName("space")) as Node?).materialXStringValue()
            return ((space) as String?).materialXViewDirection()
        case "transformmatrix":
            return compileTransformMatrix(nodeX)
        case "invertmatrix":
            return compileInvertMatrix(nodeX, context: context)
        case "creatematrix":
            return compileCreateMatrix(nodeX)
        case "transpose":
            return required(nodeX, "in").transpose()
        case "determinant":
            return required(nodeX, "in").determinant()
        case "transformnormal":
            return compileTransformNormal(nodeX)
        case "transformvector":
            return compileTransformVector(nodeX)
        case "transformpoint":
            return compileTransformPoint(nodeX)
        case "facingratio":
            return compileFacingRatio(nodeX)
        case "circle":
            return compileCircle(nodeX)
        case "checkerboard":
            return compileCheckerboard(nodeX)
        default:
            return nil
        }
    }

    static func compileConvert(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let inputElement = nodeX.getChildByName("in")
        let inputType =
            (inputElement?.type?.isEmpty == false ? inputElement?.type : nil) ?? nodeX.getNodeDefInputType("in")
        let targetType = nodeX.type

        if targetType == "boolean" {
            return nodeX.toBooleanNode(input)
        }
        if inputType == "boolean" {
            let mask = nodeX.toBooleanNode(input).select(ConstNode(float: 1), ConstNode(float: 0))
            if let targetType, materialXThreeComponentTypes.contains(targetType) {
                let componentCount = MaterialXUtils.getComponentCountForType(targetType)
                var components: [Node] = []
                for _ in 0..<componentCount { components.append(mask) }
                return makeVectorNode(type: targetType, components: components)
            }
            return convertToType(targetType, mask)
        }
        if let inputType, materialXScalarTypes.contains(inputType),
            let targetType, materialXThreeComponentTypes.contains(targetType)
        {
            let componentCount = MaterialXUtils.getComponentCountForType(targetType)
            var components: [Node] = []
            for _ in 0..<componentCount { components.append(input) }
            return makeVectorNode(type: targetType, components: components)
        }
        if let inputType, materialXThreeComponentTypes.contains(inputType),
            let targetType, materialXScalarTypes.contains(targetType)
        {
            return convertToType(targetType, (input).materialXElementNode(0))
        }
        return convertToType(targetType, input)
    }

    static func makeVectorNode(type: String, components: [Node]) -> Node {
        switch type {
        case "vector2":
            return components[0].vec2(components[1])
        case "vector3":
            return components[0].vec3(components[1], components[2])
        case "color3":
            return components[0].vec3(components[1], components[2]).color()
        default:
            return components[0].vec4(components[1], components[2], components[3])
        }
    }

    static func convertToType(_ type: String?, _ node: Node) -> Node {
        guard let type else { return node.float() }
        switch type {
        case "integer": return node.int()
        case "float": return node.float()
        case "vector2": return node.vec2()
        case "vector3": return node.vec3()
        case "vector4", "color4": return node.vec4()
        case "color3": return node.color()
        case "matrix33": return node.mat3()
        case "matrix44": return node.mat4()
        case "boolean": return node.notEqual(ConstNode(float: 0))
        default: return node.float()
        }
    }

    static func compileRemap(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "inlow", "inhigh", "outlow", "outhigh")
        let denominator = values[2].sub(values[1])
        let isDegenerate = denominator.abs().lessThan(ConstNode(float: 1e-8))
        let safeDenominator = isDegenerate.select(ConstNode(float: 1), denominator)
        let remapped = values[0].sub(values[1]).div(safeDenominator).mul(values[4].sub(values[3])).add(values[3])
        return isDegenerate.select(values[3], remapped)
    }

    static func compileRange(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "inlow", "inhigh", "outlow", "outhigh", "gamma")
        let doClamp = required(nodeX, "doclamp")
        let denominator = values[2].sub(values[1])
        let isDegenerate = denominator.abs().lessThan(ConstNode(float: 1e-8))
        let safeDenominator = isDegenerate.select(ConstNode(float: 1), denominator)
        let normalized = values[0].sub(values[1]).div(safeDenominator)
        let reciprocalGamma = ConstNode(float: 1).div(values[5])
        let gammaApplied = normalized.abs().pow(reciprocalGamma).mul(normalized.sign())
        let remapped = gammaApplied.mul(values[4].sub(values[3])).add(values[3])
        let result = isDegenerate.select(values[3], remapped)
        let clamped = result.max(values[3]).min(values[4])
        return nodeX.toBooleanNode(doClamp).select(clamped, result)
    }

    static func compileSmoothStep(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "low", "high")
        let input = values[0]
        let low = values[1]
        let high = values[2]
        let range = high.sub(low)
        let safeRange = range.abs().max(ConstNode(float: 1e-6))
        let t = input.sub(low).div(safeRange).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let hermite = t.mul(t).mul(ConstNode(float: 3).sub(ConstNode(float: 2).mul(t)))
        let fallback = input.step(high)
        let useFallback = low.step(high)
        return hermite.mix(fallback, useFallback)
    }

    static func compileSpaceInput(_ nodeX: MaterialXNode, objectNode: Node, worldNode: Node) -> Node {
        let space = ((((nodeX.getNodeByName("space")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "object"
            )
        return space == "world" ? worldNode : objectNode
    }

    static func compileNormalMap(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "scale", "normal", "tangent", "bitangent")
        return materialXNormalMapNodes(
            input: values[0],
            scale: values[1],
            normal: values[2],
            tangent: values[3],
            bitangent: values[4],
        )
    }

    static func materialXNormalMapNodes(
        input: Node,
        scale: Node,
        normal: Node,
        tangent: Node,
        bitangent: Node,
    ) -> Node {
        let mapValue = (input).materialXToVec3Channels()
        let decoded = mapValue.mul(2).sub(Vector3Node(1, 1, 1))
        let safeValue = mapValue.dot(mapValue).equal(0).select(Vector3Node(0, 0, 1), decoded)
        let scaleX = (scale).materialXElementNode(0)
        let scaleY = (scale).materialXElementNode(1)
        let blended = tangent.mul((safeValue).materialXElementNode(0).mul(scaleX))
            .add(bitangent.mul((safeValue).materialXElementNode(1).mul(scaleY)))
            .add(normal.mul((safeValue).materialXElementNode(2)))
        return blended.normalize()
    }

    static func compileHexTiledTexture(
        _ nodeX: MaterialXNode,
        context: MaterialXCompileContext,
        category: String,
    ) -> Node {
        let file = nodeX.getChildByName("file")
        if file == nil {
            nodeX.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message: "Texture node \"\(nodeX.name ?? nodeX.element)\" is missing required input \"file\".",
                nodeName: nodeX.name,
            )
            if category == "hextilednormalmap" {
                return nodeX.getNodeByName("normal") ?? NormalNode(.world).normalize()
            }
            return Vector4Node(0, 0, 0, 1)
        }
        let textureFile = file?.getTexture()
        guard let textureFile else {
            if category == "hextilednormalmap" {
                return nodeX.getNodeByName("normal") ?? NormalNode(.world).normalize()
            }
            return Vector4Node(0, 0, 0, 1)
        }
        let uvNode = required(nodeX, "texcoord")
        let tiling = required(nodeX, "tiling")
        let rotation = required(nodeX, "rotation")
        let rotationRange = required(nodeX, "rotationrange")
        let scale = required(nodeX, "scale")
        let scaleRange = required(nodeX, "scalerange")
        let offset = required(nodeX, "offset")
        let offsetRange = required(nodeX, "offsetrange")
        let falloff = required(nodeX, "falloff")

        let transformedUv = context.mxFromBottomLeftUvSpace(uvNode.mul(tiling))
        let tileData = context.mxHextileCoord(
            transformedUv,
            rotation,
            rotationRange,
            scale,
            scaleRange,
            offset,
            offsetRange,
        )
        let textureValue = textureFile.texture ?? Texture()
        var samples: [Node] = []
        for coordinate in tileData.coords {
            let sampled: Node = TextureNode(textureValue, uvNode: coordinate)
            samples.append(applyTextureColorSpace(sampled, file: file))
        }
        let c0 = (samples[0]).materialXToVec3Channels()
        let c1 = (samples[1]).materialXToVec3Channels()
        let c2 = (samples[2]).materialXToVec3Channels()
        let cw: Node
        if category == "hextilednormalmap" {
            cw = Vector3Node(1, 1, 1)
        } else {
            let falloffContrast = required(nodeX, "falloffcontrast")
            let lumaCoeffs = required(nodeX, "lumacoeffs")
            let weight = falloffContrast.mul(0.5)
            cw = Vector3Node(1, 1, 1).mix(
                c0.dot(lumaCoeffs).vec3(c1.dot(lumaCoeffs), c2.dot(lumaCoeffs)),
                weight.vec3(weight, weight),
            )
        }
        let blendWeights = context.mxHextileComputeBlendWeights(cw, tileData.weights, falloff)
        let alphaWeights = context.mxHextileComputeBlendWeights(Vector3Node(1, 1, 1), tileData.weights, falloff)
        let blendedRgb = (blendWeights).materialXElementNode(0).mul(c0)
            .add((blendWeights).materialXElementNode(1).mul(c1))
            .add((blendWeights).materialXElementNode(2).mul(c2))
        let blendedAlpha = (alphaWeights).materialXElementNode(0).mul((samples[0]).materialXElementNode(3))
            .add((alphaWeights).materialXElementNode(1).mul((samples[1]).materialXElementNode(3)))
            .add((alphaWeights).materialXElementNode(2).mul((samples[2]).materialXElementNode(3)))
        let blended = blendedRgb.vec4(blendedAlpha)

        if category == "hextilednormalmap" {
            var normalSample: Node = blended
            if let flipG = nodeX.getNodeByName("flip_g") {
                let flipped = (blended).materialXElementNode(0).vec4(
                    ConstNode(float: 1).sub((blended).materialXElementNode(1)),
                    (blended).materialXElementNode(2),
                    (blended).materialXElementNode(3),
                )
                normalSample = nodeX.toBooleanNode(flipG).select(flipped, blended)
            }
            let strength = required(nodeX, "strength")
            let normal = required(nodeX, "normal")
            let tangent = required(nodeX, "tangent")
            let bitangent = required(nodeX, "bitangent")
            return materialXNormalMapNodes(
                input: (normalSample).materialXToVec3Channels(),
                scale: strength,
                normal: normal,
                tangent: tangent,
                bitangent: bitangent,
            )
        }
        return blended
    }

    struct TextureInputs {
        let file: MaterialXNode?
        let uvNode: Node
        let textureFile: TextureNode?
        let defaultNode: Node
        let addressModes: MaterialXTextureAddressModes
    }

    static func getTextureInputs(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> TextureInputs {
        let file = nodeX.getChildByName("file")
        let uvNode = nodeX.getNodeByName("texcoord") ?? context.getTexcoordNode(0)
        let textureFile = file?.getTexture()
        let defaultNode = required(nodeX, "default")
        let addressModes = nodeX.getTextureAddressModes()
        return TextureInputs(
            file: file,
            uvNode: uvNode,
            textureFile: textureFile,
            defaultNode: defaultNode,
            addressModes: addressModes,
        )
    }

    static func sampleTexture(
        _ textureFile: TextureNode?,
        uvNode: Node,
        context: MaterialXCompileContext,
        fallback: Node,
        addressModes: MaterialXTextureAddressModes?,
        defaultNode: Node,
    ) -> Node {
        guard let textureFile else { return fallback }
        let textureUvNode = context.mxFromBottomLeftUvSpace(uvNode)
        let sampled: Node = TextureNode(textureFile.texture ?? Texture(), uvNode: textureUvNode)
        guard let addressModes else { return sampled }
        var outsideBounds: Node?
        if addressModes.u == "constant" {
            let u = (textureUvNode).materialXElementNode(0)
            outsideBounds = u.lessThan(ConstNode(float: 0)).or(u.greaterThan(ConstNode(float: 1)))
        }
        if addressModes.v == "constant" {
            let v = (textureUvNode).materialXElementNode(1)
            let vOutsideBounds = v.lessThan(ConstNode(float: 0)).or(v.greaterThan(ConstNode(float: 1)))
            if let existing = outsideBounds {
                outsideBounds = existing.or(vOutsideBounds)
            } else {
                outsideBounds = vOutsideBounds
            }
        }
        if let outsideBounds {
            return outsideBounds.select(defaultNode, sampled)
        }
        return sampled
    }

    static func applyTextureColorSpace(_ node: Node, file: MaterialXNode?) -> Node {
        guard let file, let colorSpaceNode = file.getColorSpaceNode() else { return node }
        return colorSpaceNode(node)
    }

    static func compileImageLike(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node {
        let inputs = getTextureInputs(nodeX, context: context)
        let textureDefault = (inputs.defaultNode).materialXToTextureDefaultNode(type: nodeX.type)
        let sampled = sampleTexture(
            inputs.textureFile,
            uvNode: inputs.uvNode,
            context: context,
            fallback: textureDefault,
            addressModes: inputs.addressModes,
            defaultNode: textureDefault,
        )
        return applyTextureColorSpace(sampled, file: inputs.file)
    }

    static func compileTiledImage(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node {
        let inputs = getTextureInputs(nodeX, context: context)
        let textureDefault = (inputs.defaultNode).materialXToTextureDefaultNode(type: nodeX.type)
        guard inputs.textureFile != nil else { return textureDefault }
        let uvTiling = required(nodeX, "uvtiling")
        let uvOffset = required(nodeX, "uvoffset")
        let transformedUv = context.mxTransformUv(uvTiling, uvOffset, inputs.uvNode)
        let sampled = sampleTexture(
            inputs.textureFile,
            uvNode: transformedUv,
            context: context,
            fallback: textureDefault,
            addressModes: inputs.addressModes,
            defaultNode: textureDefault,
        )
        return applyTextureColorSpace(sampled, file: inputs.file)
    }

    static func compileTriplanarProjection(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node {
        let position = required(nodeX, "position")
        let normal = required(nodeX, "normal")
        let upAxis = required(nodeX, "upaxis")
        let blend = required(nodeX, "blend")
        let defaultNode = required(nodeX, "default")
        let textureDefault = (defaultNode).materialXToTextureDefaultNode(type: nodeX.type)

        let x = (position).materialXElementNode(0)
        let y = (position).materialXElementNode(1)
        let z = (position).materialXElementNode(2)
        let xUp = upAxis.equal(ConstNode(int: 0))
        let zUp = upAxis.equal(ConstNode(int: 2))
        let texcoords: [(String, Node)] = [
            ("filex", zUp.select(y.vec2(z), z.vec2(y))),
            ("filey", xUp.select(z.vec2(x), x.vec2(z))),
            ("filez", xUp.select(y.negate().vec2(x), x.vec2(y))),
        ]
        let fourChannels = nodeX.type == "color4" || nodeX.type == "vector4"
        var samples: [Node] = []
        for (fileInput, texcoord) in texcoords {
            let file = nodeX.getChildByName(fileInput)
            let textureFile = (file != nil && file?.getValue() != "") ? file?.getTexture() : nil
            let sample = sampleTexture(
                textureFile,
                uvNode: texcoord,
                context: context,
                fallback: textureDefault,
                addressModes: nil,
                defaultNode: textureDefault,
            )
            let colorSpaceAdjusted = applyTextureColorSpace(sample, file: file)
            samples.append(fourChannels ? colorSpaceAdjusted : (colorSpaceAdjusted).materialXToVec3Channels())
        }
        let absNormal = normal.normalize().abs()
        let weights = absNormal.div(absNormal.dot(Vector3Node(1, 1, 1))).pow(
            ConstNode(float: 1).div(blend.clamp(ConstNode(float: 0.03), ConstNode(float: 1)))
        )
        let normalizedWeights = weights.div(weights.dot(Vector3Node(1, 1, 1)))
        return samples[0].mul((normalizedWeights).materialXElementNode(0))
            .add(samples[1].mul((normalizedWeights).materialXElementNode(1)))
            .add(samples[2].mul((normalizedWeights).materialXElementNode(2)))
    }

    static func compileTransformMatrix(_ nodeX: MaterialXNode) -> Node {
        let inputType = nodeX.getNodeDefInputType("in")
        let matrixType = nodeX.getNodeDefInputType("mat")
        let inNode = required(nodeX, "in")
        let matrixNode = required(nodeX, "mat")
        if inputType == "vector2" {
            let transformed = matrixNode.mul(
                (inNode).materialXElementNode(0).vec3((inNode).materialXElementNode(1), 1)
            )
            return (transformed).materialXElementNode(0).vec2((transformed).materialXElementNode(1))
        }
        if inputType == "vector3" && matrixType == "matrix33" {
            return matrixNode.mul(
                (inNode).materialXElementNode(0).vec3(
                    (inNode).materialXElementNode(1),
                    (inNode).materialXElementNode(2),
                )
            )
        }
        if inputType == "vector3" {
            let transformed = matrixNode.mul(
                (inNode).materialXElementNode(0).vec4(
                    (inNode).materialXElementNode(1),
                    (inNode).materialXElementNode(2),
                    ConstNode(float: 1),
                )
            )
            return (transformed).materialXElementNode(0).vec3(
                (transformed).materialXElementNode(1),
                (transformed).materialXElementNode(2),
            )
        }
        return matrixNode.mul(
            (inNode).materialXElementNode(0).vec4(
                (inNode).materialXElementNode(1),
                (inNode).materialXElementNode(2),
                (inNode).materialXElementNode(3),
            )
        )
    }

    static func compileCreateMatrix(_ nodeX: MaterialXNode) -> Node {
        if nodeX.type == "matrix44" {
            let vector3Input = nodeX.getNodeDefInputType("in1") == "vector3"
            func toVec4(_ name: String, _ w: Float) -> Node {
                let input = required(nodeX, name)
                if vector3Input {
                    return (input).materialXElementNode(0).vec4(
                        (input).materialXElementNode(1),
                        (input).materialXElementNode(2),
                        ConstNode(float: w),
                    )
                }
                return input
            }
            let in1 = toVec4("in1", 0)
            let in2 = toVec4("in2", 0)
            let in3 = toVec4("in3", 0)
            let in4 = toVec4("in4", 1)
            return MaterialXMatrixConstructorNode(columns: [in1, in2, in3, in4], size: 4)
        }
        let in1 = required(nodeX, "in1")
        let in2 = required(nodeX, "in2")
        let in3 = required(nodeX, "in3")
        return MaterialXMatrixConstructorNode(columns: [in1, in2, in3], size: 3)
    }

    static func compileInvertMatrix(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node? {
        let inputNode = nodeX.getChildByName("in")
        let matrixType = inputNode?.type
        let isMatrixType = matrixType == "matrix33" || matrixType == "matrix44"
        if let inputNode, inputNode.isConst, isMatrixType, let matrixType {
            let size = matrixType == "matrix33" ? 3 : 4
            let identityValues = size == 3 ? context.identityMat3Values : context.identityMat4Values
            let matrixValues = inputNode.getVector()
            if let invertedValues = context.invertConstantMatrixValues(matrixValues, size) {
                return (size).materialXCreateMatrixNodeFromRowMajor(values: invertedValues)
            }
            nodeX.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message: "Matrix input for \"\(nodeX.name ?? nodeX.element)\" is singular; using identity fallback.",
                nodeName: nodeX.name,
            )
            return (size).materialXCreateMatrixNodeFromRowMajor(values: identityValues)
        }
        let inNode = required(nodeX, "in")
        if isMatrixType {
            return inNode.inverse()
        }
        return inNode
    }

    static func compileTransformNormal(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let from = ((((nodeX.getNodeByName("fromspace")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "world"
            )
        let to = ((((nodeX.getNodeByName("tospace")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "world"
            )
        let normal = input.vec3()
        if from == to { return normal.normalize() }
        if from == "object" && to == "world" {
            return normal.mul(ConvertNode(ModelNode(.normalMatrix), convertTo: "mat3")).normalize()
        }
        return normal.mul(MaterialXMatrix3FromMatrix4Node(ModelNode(.worldMatrix))).normalize()
    }

    static func compileTransformVector(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let from = ((((nodeX.getNodeByName("fromspace")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "world"
            )
        let to = ((((nodeX.getNodeByName("tospace")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "world"
            )
        let vector = input.vec3()
        if from == to { return vector }
        if from == "object" && to == "world" {
            return vector.mul(MaterialXMatrix3FromMatrix4Node(ModelNode(.worldMatrix)))
        }
        return vector
    }

    static func compileTransformPoint(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let from = ((((nodeX.getNodeByName("fromspace")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "world"
            )
        let to = ((((nodeX.getNodeByName("tospace")) as Node?).materialXStringValue()) as String?)
            .materialXNormalizeSpaceName(
                fallback: "world"
            )
        let point = input.vec3()
        if from == to { return point }
        let point4 = point.vec4(1)
        let matrix =
            from == "object" && to == "world"
            ? ModelNode(.worldMatrix)
            : ModelNode(.worldMatrix).inverse()
        let transformed = matrix.mul(point4)
        return (transformed).materialXElementNode(0).vec3(
            (transformed).materialXElementNode(1),
            (transformed).materialXElementNode(2),
        )
    }

    static func compileViewDirection(_ nodeX: MaterialXNode) -> Node {
        ((((nodeX.getNodeByName("space")) as Node?).materialXStringValue()) as String?).materialXViewDirection()
    }

    static func compileFacingRatio(_ nodeX: MaterialXNode) -> Node {
        let viewdirection = required(nodeX, "viewdirection")
        let normal = required(nodeX, "normal")
        let faceforward = nodeX.toBooleanNode(required(nodeX, "faceforward"))
        let invert = nodeX.toBooleanNode(required(nodeX, "invert"))
        let cosine = viewdirection.dot(normal)
        let facing = faceforward.select(cosine.abs(), cosine.mul(-1))
        return invert.select(ConstNode(float: 1).sub(facing), facing)
    }

    static func compileCircle(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "texcoord", "center", "radius")
        let delta = values[0].sub(values[1])
        let distanceSquared = delta.dot(delta)
        let radiusSquared = values[2].mul(values[2])
        return distanceSquared.greaterThan(radiusSquared).select(ConstNode(float: 0), ConstNode(float: 1))
    }

    static func compileCheckerboard(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "color1", "color2", "uvtiling", "uvoffset", "texcoord")
        let tiledUv = values[4].mul(values[2]).sub(values[3])
        let checkerMix = tiledUv.floor().dot(Vector2Node(1, 1)).sub(
            ConstNode(float: 2).mul(tiledUv.floor().dot(Vector2Node(1, 1)).div(2))
        )
        return values[1].mix(values[0], checkerMix)
    }
}

// MARK: - Surface mapping

extension MaterialXNode {
    fileprivate func materialXApplySurfaceMapping(to material: NodeMaterial) -> Bool {
        switch self.element {
        case "surface_unlit":
            (self).materialXApplySurfaceUnlit(to: material)
            return true
        case "standard_surface":
            (self).materialXApplyStandardSurface(to: material)
            return true
        case "gltf_pbr":
            (self).materialXApplyGltfPbr(to: material)
            return true
        case "open_pbr_surface":
            (self).materialXApplyOpenPbr(to: material)
            return true
        case "displacement":
            (self).materialXApplyDisplacement(to: material)
            return true
        default:
            return false
        }
    }
}

extension MaterialXNode {
    fileprivate func materialXAuthoredNodes() -> [String: Node] {
        var authored: [String: Node] = [:]
        for (name, value) in self.getNodes() {
            if let value {
                authored[name] = value
            }
        }
        return authored
    }
}

extension MaterialXNode {
    fileprivate func materialXMergedInputNodes() -> [String: Node] {
        var inputs = self.getDefaultInputNodes()
        for (name, value) in (self).materialXAuthoredNodes() {
            inputs[name] = value
        }
        return inputs
    }
}

extension Dictionary where Key == String, Value == Node {
    fileprivate func materialXInputValue(_ name: String, fallback: Node) -> Node {
        self[name] ?? fallback
    }
}

extension NodeMaterial {
    fileprivate func materialXSetTransmissionFlags(
        transmissionNode: Node?,
        opacityNode: Node?,
        allowOpacityTransparency: Bool = true,
    ) {
        if allowOpacityTransparency && ((opacityNode) as Node?).materialXIsMeaningfulNode(target: 1) {
            self.transparent = true
        }
        if ((transmissionNode) as Node?).materialXIsMeaningfulNode() {
            self.side = DoubleSide
            self.transparent = true
        }
    }
}

extension MaterialXNode {
    fileprivate func materialXApplySurfaceUnlit(to material: NodeMaterial) {
        let inputs = (self).materialXMergedInputNodes()
        let emission = (inputs).materialXInputValue("emission", fallback: ConstNode(float: 0))
        let emissionColor = (inputs).materialXInputValue("emission_color", fallback: Vector3Node(0, 0, 0))
        let opacity = (inputs).materialXInputValue("opacity", fallback: ConstNode(float: 1))
        material.colorNode = emissionColor.mul(emission).mul(opacity)

        if ((inputs["opacity"]) as Node?).materialXIsMeaningfulNode(target: 1)
            || ((inputs["transmission"]) as Node?).materialXIsMeaningfulNode()
        {
            let transmission = (inputs).materialXInputValue("transmission", fallback: ConstNode(float: 0))
            let transmissionColor = (inputs).materialXInputValue("transmission_color", fallback: Vector3Node(1, 1, 1))
            let transparency = Vector3Node(1, 1, 1).mix(transmissionColor.mul(transmission), opacity)
            material.opacityNode = ConstNode(float: 1).sub(
                transparency.dot(Vector3Node(1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0))
            )
            material.transparent = true
            material.blending = CustomBlending
            material.blendEquation = AddEquation
            material.blendSrc = OneFactor
            material.blendDst = OneMinusSrcAlphaFactor
        }
    }
}

extension MaterialXNode {
    fileprivate func materialXApplyStandardSurface(to material: NodeMaterial) {
        let inputs = (self).materialXMergedInputNodes()
        let authored = (self).materialXAuthoredNodes()
        let base = (inputs).materialXInputValue("base", fallback: ConstNode(float: 1))
        let baseColor = (inputs).materialXInputValue("base_color", fallback: Vector3Node(0.8, 0.8, 0.8))
        let coat = inputs["coat"]
        let coatEnabled = ((coat) as Node?).materialXIsMeaningfulNode()
        let sheenEnabled = ((inputs["sheen"]) as Node?).materialXIsMeaningfulNode()
        let transmission = inputs["transmission"]
        let transmissionEnabled = ((transmission) as Node?).materialXIsMeaningfulNode()
        let thinFilmEnabled = ((inputs["thin_film_thickness"]) as Node?).materialXIsMeaningfulNode()

        var colorNode: Node = base.mul(baseColor)
        if coatEnabled {
            colorNode = colorNode.mul((inputs).materialXInputValue("coat_color", fallback: Vector3Node(1, 1, 1)))
        }
        if transmissionEnabled {
            colorNode = colorNode.mix(
                (inputs).materialXInputValue("transmission_color", fallback: Vector3Node(1, 1, 1)),
                transmission ?? ConstNode(float: 0),
            )
        }
        let opacityNode = ((inputs).materialXInputValue("opacity", fallback: ConstNode(float: 1))).materialXElementNode(
            0
        )

        material.colorNode = colorNode
        if ((opacityNode) as Node?).materialXIsMeaningfulNode(target: 1) {
            material.opacityNode = opacityNode
        }
        if let normal = authored["normal"] {
            material.normalNode = normal
        }
        if let coatNormal = authored["coat_normal"] {
            material.userData["materialx.coatNormal"] = coatNormal
        }
        if transmissionEnabled {
            material.side = DoubleSide
            material.transparent = true
        }
        if sheenEnabled || coatEnabled || thinFilmEnabled {
            material.userData["materialx.surface"] = self.element
        }
        if !((inputs["emission"]) as Node?).materialXIsEffectivelyZero(), let emission = inputs["emission"],
            let emissionColor = inputs["emission_color"]
        {
            material.userData["materialx.emission"] = emissionColor.mul(emission)
        }
        (material).materialXSetTransmissionFlags(transmissionNode: transmission, opacityNode: opacityNode)
    }
}

extension MaterialXNode {
    fileprivate func materialXApplyGltfPbr(to material: NodeMaterial) {
        let inputs = (self).materialXMergedInputNodes()
        let authored = (self).materialXAuthoredNodes()
        let alphaModeLiteral = ((inputs["alpha_mode"]) as Node?).materialXGetConstNumber()
        let alphaMode = alphaModeLiteral == nil ? 2 : Int((alphaModeLiteral ?? 2).rounded())
        let isAlphaMaskMode = alphaMode == 1
        let isAlphaBlendMode = alphaMode == 2
        let alpha = (inputs).materialXInputValue("alpha", fallback: ConstNode(float: 1))
        let opacityNode = alphaMode == 0 ? ConstNode(float: 1) : alpha
        let transmission = inputs["transmission"]
        let transmissionEnabled = ((transmission) as Node?).materialXIsMeaningfulNode()
        let clearcoatEnabled = ((inputs["clearcoat"]) as Node?).materialXIsMeaningfulNode()
        let clearcoat = inputs["clearcoat"]
        let clearcoatRoughness = inputs["clearcoat_roughness"]
        let clearcoatNormal = authored["clearcoat_normal"]
        let iridescenceEnabled = ((inputs["iridescence"]) as Node?).materialXIsMeaningfulNode()
        let iridescence = inputs["iridescence"]
        let iridescenceIOR = inputs["iridescence_ior"]
        let iridescenceThickness = inputs["iridescence_thickness"]

        material.colorNode = (inputs).materialXInputValue("base_color", fallback: Vector4Node(1, 1, 1, 1))
        if let roughness = ((inputs["roughness"]) as Node?).materialXGetConstNumber() {
            material.userData["materialx.roughness"] = roughness
        }
        if let metalness = ((inputs["metallic"]) as Node?).materialXGetConstNumber() {
            material.userData["materialx.metalness"] = metalness
        }
        if let occlusion = inputs["occlusion"] {
            material.aoNode = occlusion
        }
        if ((opacityNode) as Node?).materialXIsMeaningfulNode(target: 1) {
            material.opacityNode = opacityNode
        }
        if isAlphaMaskMode {
            if let cutoff = inputs["alpha_cutoff"] {
                material.alphaTestNode = cutoff
                if let value = ((cutoff) as Node?).materialXGetConstNumber() {
                    material.alphaTest = value
                }
            }
        }
        if clearcoatEnabled {
            material.userData["materialx.clearcoat"] = clearcoat as Any
            if let clearcoatRoughness { material.userData["materialx.clearcoatRoughness"] = clearcoatRoughness }
            if let clearcoatNormal { material.userData["materialx.clearcoatNormal"] = clearcoatNormal }
        }
        if iridescenceEnabled {
            if let iridescence { material.userData["materialx.iridescence"] = iridescence }
            if let iridescenceIOR { material.userData["materialx.iridescenceIOR"] = iridescenceIOR }
            if let iridescenceThickness { material.userData["materialx.iridescenceThickness"] = iridescenceThickness }
        }
        if let normal = authored["normal"] {
            material.normalNode = normal
        }
        if transmissionEnabled { material.side = DoubleSide }
        if isAlphaBlendMode || ((opacityNode) as Node?).materialXIsMeaningfulNode(target: 1) || transmissionEnabled {
            material.transparent = true
        }
        (material).materialXSetTransmissionFlags(
            transmissionNode: transmission,
            opacityNode: opacityNode,
            allowOpacityTransparency: isAlphaBlendMode,
        )
    }
}

extension MaterialXNode {
    fileprivate func materialXApplyOpenPbr(to material: NodeMaterial) {
        let inputs = (self).materialXMergedInputNodes()
        let authored = (self).materialXAuthoredNodes()
        let baseWeight = (inputs).materialXInputValue("base_weight", fallback: ConstNode(float: 1))
        let baseColor = (inputs).materialXInputValue("base_color", fallback: Vector3Node(1, 1, 1))
        material.colorNode = baseWeight.mul(baseColor)
        if let roughness = ((inputs["specular_roughness"]) as Node?).materialXGetConstNumber() {
            material.userData["materialx.roughness"] = roughness
        }
        if let metalness = ((inputs["base_metalness"]) as Node?).materialXGetConstNumber() {
            material.userData["materialx.metalness"] = metalness
        }
        if let opacity = inputs["geometry_opacity"] {
            if ((opacity) as Node?).materialXIsMeaningfulNode(target: 1) {
                material.opacityNode = opacity
                material.transparent = true
            }
        }
        if let normal = authored["geometry_normal"] {
            material.normalNode = normal
        }
        if let coatNormal = authored["geometry_coat_normal"] {
            material.userData["materialx.coatNormal"] = coatNormal
        }
        let transmissionEnabled = ((inputs["transmission_weight"]) as Node?).materialXIsMeaningfulNode()
        if transmissionEnabled {
            material.transparent = true
            material.side = DoubleSide
        }
        if ((inputs["fuzz_weight"]) as Node?).materialXIsMeaningfulNode() {
            material.userData["materialx.fuzzWeight"] = inputs["fuzz_weight"] as Any
        }
        if ((inputs["coat_weight"]) as Node?).materialXIsMeaningfulNode() {
            material.userData["materialx.coatWeight"] = inputs["coat_weight"] as Any
        }
        if ((inputs["thin_film_weight"]) as Node?).materialXIsMeaningfulNode() {
            material.userData["materialx.thinFilmWeight"] = inputs["thin_film_weight"] as Any
        }
        if !((inputs["emission_luminance"]) as Node?).materialXIsEffectivelyZero() {
            material.userData["materialx.emissionColor"] = inputs["emission_luminance"] as Any
        }
    }
}

extension MaterialXNode {
    fileprivate func materialXApplyDisplacement(to material: NodeMaterial) {
        let inputs = (self).materialXMergedInputNodes()
        let displacement = (inputs).materialXInputValue("displacement", fallback: ConstNode(float: 0))
        if ((displacement) as Node?).materialXIsEffectivelyZero() { return }
        let scale = (inputs).materialXInputValue("scale", fallback: ConstNode(float: 1))
        let inputType = self.getNodeDefInputType("displacement") ?? self.getChildByName("displacement")?.type
        let offset: Node
        if inputType == "vector3" {
            let vector = displacement.vec3().mul(scale)
            offset = NormalNode(.local).normalize().mul((vector).materialXElementNode(2))
        } else {
            offset = NormalNode(.local).normalize().mul(displacement.float().mul(scale))
        }
        material.positionNode = PositionNode(.local).add(offset)
    }
}

private enum MaterialXDocumentPrivateSupport: Sendable {
    fileprivate static func materialXConstantNumber(_ value: Any?) -> Float? {
        switch value {
        case let value as Float: return value
        case let value as Double: return Float(value)
        case let value as Int: return Float(value)
        case let value as UInt: return Float(value)
        case let value as Bool: return value ? 1 : 0
        case let value as NSNumber: return value.floatValue
        default: return nil
        }
    }
}
