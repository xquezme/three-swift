import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeTextures

// MARK: - Constants and value helpers

private let materialXCompileScalarTypes: Set<String> = ["boolean", "integer", "float"]
private let materialXCompileThreeComponentTypes: Set<String> = [
    "vector2", "vector3", "vector4", "color3", "color4",
]
private let materialXCompileSwitchMinIndex = 1
private let materialXCompileSwitchMaxIndex = 10
private let materialXCompileBooleanOperators: Set<String> = [
    "&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">=",
]

extension Node {
    fileprivate func elementNode(_ index: Int) -> Node {
        let components = ["x", "y", "z", "w"]
        let safeIndex = Swift.max(0, Swift.min(index, components.count - 1))
        return SplitNode(self, components: components[safeIndex])
    }
}

extension Node {
    fileprivate func toVec3Channels() -> Node {
        (self).elementNode(0).vec3((self).elementNode(1), (self).elementNode(2))
    }
}

extension Node {
    fileprivate func toBooleanNode() -> Node {
        if self.nodeType == "bool" { return self }
        if let operatorNode = self as? OperatorNode,
            materialXCompileBooleanOperators.contains(operatorNode.op)
        {
            return self
        }
        if let constant = self as? ConstNode {
            if let value = constant.value as? Bool { return ConstNode(bool: value) }
            if let number = MaterialXCompileRegistryPrivateSupport.constantNumber(constant.value) {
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

extension Optional where Wrapped == Node {
    fileprivate func stringValue() -> String? {
        guard let self else { return nil }
        if let constant = self as? ConstNode, let value = constant.value as? String {
            return value
        }
        if let convert = self as? ConvertNode {
            return ((convert.node) as Node?).stringValue()
        }
        return nil
    }
}

extension Optional where Wrapped == String {
    fileprivate func parseIntValue() -> Int {
        guard let self else { return 0 }
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        var sign = 1
        var index = trimmed.startIndex
        if index < trimmed.endIndex, trimmed[index] == "-" {
            sign = -1
            index = trimmed.index(after: index)
        } else if index < trimmed.endIndex, trimmed[index] == "+" {
            index = trimmed.index(after: index)
        }
        var digits = ""
        while index < trimmed.endIndex, trimmed[index].isNumber {
            digits.append(trimmed[index])
            index = trimmed.index(after: index)
        }
        guard !digits.isEmpty, let parsed = Int(digits) else { return 0 }
        return sign * parsed
    }
}

extension Node {
    fileprivate func toBooleanMaskNode() -> Node {
        (self).toBooleanNode().select(ConstNode(float: 1), ConstNode(float: 0))
    }
}

extension Optional where Wrapped == String {
    fileprivate func getZeroNodeForType() -> Node {
        switch self {
        case "vector2": return Vector2Node(0, 0)
        case "vector3", "color3": return Vector3Node(0, 0, 0)
        case "vector4", "color4": return Vector4Node(0, 0, 0, 0)
        default: return ConstNode(float: 0)
        }
    }
}

extension Node {
    fileprivate func toTextureDefaultNode(_ type: String?) -> Node {
        switch type {
        case "vector2":
            return (self).elementNode(0).vec4((self).elementNode(1), ConstNode(float: 0), ConstNode(float: 1))
        case "vector3", "color3":
            return (self).elementNode(0).vec4((self).elementNode(1), (self).elementNode(2), ConstNode(float: 1))
        case "vector4", "color4":
            return ConvertNode(self, convertTo: "vec4")
        default:
            return self.vec4(ConstNode(float: 0), ConstNode(float: 0), ConstNode(float: 1))
        }
    }
}

extension MaterialXNode {
    fileprivate func inputNode(_ name: String) -> Node {
        self.getNodeByName(name) ?? ConstNode(float: 0)
    }
}

// MARK: - Texture helpers
private struct MaterialXCompileRegistryTextureInputs {
    let file: MaterialXNode?
    let uvNode: Node
    let textureFile: TextureNode?
    let defaultNode: Node
    let addressModes: MaterialXTextureAddressModes
}

extension MaterialXNode {
    fileprivate func getTextureInputs(compileContext: MaterialXCompileContext) -> MaterialXCompileRegistryTextureInputs
    {
        let file = self.getChildByName("file")
        let uvNode = self.getNodeByName("texcoord") ?? compileContext.getTexcoordNode(0)
        let textureFile = file?.getTexture()
        let defaultNode = self.getNodeByName("default") ?? ConstNode(float: 0)
        let addressModes = self.getTextureAddressModes()
        return MaterialXCompileRegistryTextureInputs(
            file: file,
            uvNode: uvNode,
            textureFile: textureFile,
            defaultNode: defaultNode,
            addressModes: addressModes,
        )
    }
}

extension Node {
    fileprivate func applyTextureAddressModeDefault(
        uvNode: Node,
        addressModes: MaterialXTextureAddressModes,
        defaultNode: Node,
    ) -> Node {
        var outsideBounds: Node?
        if addressModes.u == "constant" {
            let u = (uvNode).elementNode(0)
            outsideBounds = u.lessThan(ConstNode(float: 0)).or(u.greaterThan(ConstNode(float: 1)))
        }
        if addressModes.v == "constant" {
            let v = (uvNode).elementNode(1)
            let vOutsideBounds = v.lessThan(ConstNode(float: 0)).or(v.greaterThan(ConstNode(float: 1)))
            if let existing = outsideBounds {
                outsideBounds = existing.or(vOutsideBounds)
            } else {
                outsideBounds = vOutsideBounds
            }
        }
        if let outsideBounds {
            return outsideBounds.select(defaultNode, self)
        }
        return self
    }
}

extension Optional where Wrapped == TextureNode {
    fileprivate func sampleTexture(
        uvNode: Node,
        compileContext: MaterialXCompileContext,
        fallback: Node,
        addressModes: MaterialXTextureAddressModes? = nil,
        defaultNode: Node? = nil,
    ) -> Node {
        guard let self else { return fallback }
        let textureUvNode = compileContext.mxFromBottomLeftUvSpace(uvNode)
        let sampled: Node = TextureNode(self.texture ?? Texture(), uvNode: textureUvNode)
        guard let addressModes else { return sampled }
        return (sampled).applyTextureAddressModeDefault(
            uvNode: textureUvNode,
            addressModes: addressModes,
            defaultNode: defaultNode ?? fallback,
        )
    }
}
private final class MaterialXCompileRegistryTextureGradientNode: Node {
    private let samplerNode: TextureNode
    private let gradX: Node
    private let gradY: Node

    init(texture: Texture, uvNode: Node, gradX: Node, gradY: Node) {
        self.samplerNode = TextureNode(texture, uvNode: uvNode)
        self.gradX = gradX
        self.gradY = gradY
        super.init("vec4")
    }

    override func childNodes() -> [Node] { [samplerNode, gradX, gradY] }

    override func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let sampleSnippet = builder.build(samplerNode, "vec4")
        let gradientX = builder.build(gradX, "vec2")
        let gradientY = builder.build(gradY, "vec2")
        guard sampleSnippet.contains(".sample("), sampleSnippet.hasSuffix(")") else {
            return sampleSnippet
        }
        let prefix = String(sampleSnippet.dropLast())
        return "\(prefix), gradient2d(\(gradientX), \(gradientY)))"
    }
}

extension TextureNode {
    fileprivate func sampleTextureGradient(uvNode: Node, ddx: Node, ddy: Node) -> Node {
        MaterialXCompileRegistryTextureGradientNode(
            texture: self.texture ?? Texture(),
            uvNode: uvNode,
            gradX: ddx,
            gradY: ddy,
        )
    }
}

extension Node {
    fileprivate func applyTextureColorSpace(file: MaterialXNode?) -> Node {
        guard let file, let colorSpaceNode = file.getColorSpaceNode() else { return self }
        return colorSpaceNode(self)
    }
}

// MARK: - Basic node handlers

extension Optional where Wrapped == String {
    fileprivate func makeVectorNode(components: [Node]) -> Node {
        switch self {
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
}

extension MaterialXNode {
    fileprivate func compileConvertNode() -> Node {
        let input = (self).inputNode("in")
        let inputElement = self.getChildByName("in")
        let inputType =
            (inputElement?.type?.isEmpty == false ? inputElement?.type : nil)
            ?? self.getNodeDefInputType("in")
        let targetType = self.type
        let converter: (@Sendable (Node) -> Node) =
            self.getClassFromType(targetType) ?? { node in
                node.float()
            }

        if targetType == "boolean" {
            return (input).toBooleanNode()
        }

        if inputType == "boolean" {
            let inputMask = (input).toBooleanMaskNode()
            if let targetType, materialXCompileThreeComponentTypes.contains(targetType) {
                let componentCount = MaterialXUtils.getComponentCountForType(targetType)
                return ((targetType) as String?).makeVectorNode(
                    components: Array(repeating: inputMask, count: componentCount)
                )
            }
            return converter(inputMask)
        }

        if let inputType, materialXCompileScalarTypes.contains(inputType),
            let targetType, materialXCompileThreeComponentTypes.contains(targetType)
        {
            let componentCount = MaterialXUtils.getComponentCountForType(targetType)
            return ((targetType) as String?).makeVectorNode(components: Array(repeating: input, count: componentCount))
        }

        if let inputType, materialXCompileThreeComponentTypes.contains(inputType),
            let targetType, materialXCompileScalarTypes.contains(targetType)
        {
            return converter((input).elementNode(0))
        }

        return converter(input)
    }
}

extension MaterialXNode {
    fileprivate func compileConstantNode() -> Node? {
        self.getNodeByName("value")
    }
}

extension MaterialXNode {
    fileprivate func compileArtisticIorNode(out: String?) -> Node {
        let reflectivity = (self).inputNode("reflectivity").clamp(
            Vector3Node(0, 0, 0),
            Vector3Node(0.99, 0.99, 0.99),
        )
        let edgeColor = (self).inputNode("edge_color")
        let one = Vector3Node(1, 1, 1)
        let sqrtReflectivity = reflectivity.sqrt()
        let nMin = one.sub(reflectivity).div(one.add(reflectivity))
        let nMax = one.add(sqrtReflectivity).div(one.sub(sqrtReflectivity))
        let ior = nMax.mix(nMin, edgeColor)
        let iorPlusOne = ior.add(one)
        let iorMinusOne = ior.sub(one)
        let k2 =
            (iorPlusOne.mul(iorPlusOne).mul(reflectivity)
            .sub(iorMinusOne.mul(iorMinusOne))
            .div(one.sub(reflectivity))).max(Vector3Node(0, 0, 0))
        let extinction = k2.sqrt()
        return out == "extinction" ? extinction : ior
    }
}

extension MaterialXNode {
    fileprivate func compileBooleanConditionalNode() -> Node? {
        guard self.type == "boolean" else { return nil }
        guard
            self.element == "ifgreater"
                || self.element == "ifgreatereq"
                || self.element == "ifequal"
        else {
            return nil
        }

        let value1 = (self).inputNode("value1")
        let value2 = (self).inputNode("value2")

        if self.element == "ifgreater" { return value1.greaterThan(value2) }
        if self.element == "ifgreatereq" { return value1.greaterThanEqual(value2) }
        if self.element == "ifequal" { return value1.equal(value2) }
        return nil
    }
}

extension MaterialXNode {
    fileprivate func compileClampNode() -> Node {
        let inNode = (self).inputNode("in")
        let low = (self).inputNode("low")
        let high = (self).inputNode("high")
        return inNode.max(low).min(high)
    }
}

extension MaterialXNode {
    fileprivate func compileNormalizeNode() -> Node {
        let inNode = (self).inputNode("in")
        let zeroNode = ((self.type) as String?).getZeroNodeForType()
        let lengthSquared = inNode.dot(inNode)
        let safeLengthSquared = lengthSquared.max(ConstNode(float: 1e-8))
        let normalized = inNode.mul(ConstNode(float: 1).div(safeLengthSquared.sqrt()))
        return lengthSquared.abs().lessThan(ConstNode(float: 1e-8)).select(zeroNode, normalized)
    }
}

extension MaterialXNode {
    fileprivate func compileRemapNode() -> Node {
        let inNode = (self).inputNode("in")
        let inLow = (self).inputNode("inlow")
        let inHigh = (self).inputNode("inhigh")
        let outLow = (self).inputNode("outlow")
        let outHigh = (self).inputNode("outhigh")
        let denominator = inHigh.sub(inLow)
        let isDegenerate = denominator.abs().lessThan(ConstNode(float: 1e-8))
        let safeDenominator = isDegenerate.select(ConstNode(float: 1), denominator)
        let remapped = inNode.sub(inLow).div(safeDenominator)
            .mul(outHigh.sub(outLow))
            .add(outLow)
        return isDegenerate.select(outLow, remapped)
    }
}

extension MaterialXNode {
    fileprivate func compileRangeNode() -> Node {
        let inNode = (self).inputNode("in")
        let inLow = (self).inputNode("inlow")
        let inHigh = (self).inputNode("inhigh")
        let outLow = (self).inputNode("outlow")
        let outHigh = (self).inputNode("outhigh")
        let gamma = (self).inputNode("gamma")
        let doClamp = (self).inputNode("doclamp")

        let denominator = inHigh.sub(inLow)
        let isDegenerate = denominator.abs().lessThan(ConstNode(float: 1e-8))
        let safeDenominator = isDegenerate.select(ConstNode(float: 1), denominator)
        let normalized = inNode.sub(inLow).div(safeDenominator)
        let reciprocalGamma = ConstNode(float: 1).div(gamma)
        let gammaApplied = normalized.abs().pow(reciprocalGamma).mul(normalized.sign())
        let remapped = gammaApplied.mul(outHigh.sub(outLow)).add(outLow)
        let result = isDegenerate.select(outLow, remapped)
        let clamped = result.max(outLow).min(outHigh)
        return (doClamp).toBooleanNode().select(clamped, result)
    }
}

extension MaterialXNode {
    fileprivate func getSwitchBranchNode(_ index: Int) -> Node {
        self.getNodeByName("in\(index)") ?? ConstNode(float: 0)
    }
}

extension MaterialXNode {
    fileprivate func compileSwitchNode() -> Node {
        let fallbackNode = (self).getSwitchBranchNode(materialXCompileSwitchMinIndex)
        let whichNodeValue = (self).inputNode("which")
        let switchIndex = whichNodeValue.float().floor().add(ConstNode(float: 1))
        let whichNode = switchIndex.clamp(
            ConstNode(float: Float(materialXCompileSwitchMinIndex)),
            ConstNode(float: Float(materialXCompileSwitchMaxIndex)),
        )

        var result = fallbackNode
        if materialXCompileSwitchMinIndex + 1 <= materialXCompileSwitchMaxIndex {
            for branchIndex in (materialXCompileSwitchMinIndex + 1)...materialXCompileSwitchMaxIndex {
                let branchNode = (self).getSwitchBranchNode(branchIndex)
                result = whichNode.equal(ConstNode(float: Float(branchIndex))).select(branchNode, result)
            }
        }
        return result
    }
}

extension MaterialXNode {
    fileprivate func compileSpaceInputNode(objectNode: Node, worldNode: Node) -> Node {
        let spaceValue =
            ((self.getNodeByName("space")) as Node?).stringValue()
            ?? self.getChildByName("space")?.getValue()
        let space = MaterialXUtils.normalizeSpaceName(spaceValue, fallback: "object")
        return space == "world" ? worldNode : objectNode
    }
}

extension MaterialXNode {
    fileprivate func compileNormalizedSpaceInputNode(objectNode: Node, worldNode: Node) -> Node {
        (self).compileSpaceInputNode(objectNode: objectNode, worldNode: worldNode).normalize()
    }
}

extension MaterialXNode {
    fileprivate func compileTexcoordNode(compileContext: MaterialXCompileContext) -> Node {
        let indexNode = self.getChildByName("index")
        let index = ((indexNode?.getValue()) as String?).parseIntValue()
        return compileContext.getTexcoordNode(index)
    }
}

extension MaterialXNode {
    fileprivate func compileGeomColorNode() -> Node {
        let indexNode = self.getChildByName("index")
        let index = ((indexNode?.getValue()) as String?).parseIntValue()
        return VertexColorNode(index)
    }
}

// MARK: - Texture node handlers

extension MaterialXNode {
    fileprivate func compileImageLikeNode(compileContext: MaterialXCompileContext) -> Node {
        let inputs = (self).getTextureInputs(compileContext: compileContext)
        let textureDefault = (inputs.defaultNode).toTextureDefaultNode(self.type)
        let node = ((inputs.textureFile) as TextureNode?).sampleTexture(
            uvNode: inputs.uvNode,
            compileContext: compileContext,
            fallback: textureDefault,
            addressModes: inputs.addressModes,
            defaultNode: textureDefault,
        )
        return (node).applyTextureColorSpace(file: inputs.file)
    }
}

extension MaterialXNode {
    fileprivate func compileTiledImageNode(compileContext: MaterialXCompileContext) -> Node {
        let inputs = (self).getTextureInputs(compileContext: compileContext)
        let textureDefault = (inputs.defaultNode).toTextureDefaultNode(self.type)
        guard inputs.textureFile != nil else { return textureDefault }
        let uvTiling = (self).inputNode("uvtiling")
        let uvOffset = (self).inputNode("uvoffset")
        let transformedUv = compileContext.mxTransformUv(uvTiling, uvOffset, inputs.uvNode)
        let node = ((inputs.textureFile) as TextureNode?).sampleTexture(
            uvNode: transformedUv,
            compileContext: compileContext,
            fallback: textureDefault,
            addressModes: inputs.addressModes,
            defaultNode: textureDefault,
        )
        return (node).applyTextureColorSpace(file: inputs.file)
    }
}

extension MaterialXNode {
    fileprivate func compileTriplanarProjectionNode(compileContext: MaterialXCompileContext) -> Node {
        let position = (self).inputNode("position")
        let normal = (self).inputNode("normal")
        let upAxis = (self).inputNode("upaxis")
        let blend = (self).inputNode("blend")
        let defaultNode = (self).inputNode("default")
        let textureDefault = (defaultNode).toTextureDefaultNode(self.type)

        let x = (position).elementNode(0)
        let y = (position).elementNode(1)
        let z = (position).elementNode(2)
        let xUp = upAxis.equal(ConstNode(int: 0))
        let zUp = upAxis.equal(ConstNode(int: 2))
        let texcoords: [(String, Node)] = [
            ("filex", zUp.select(y.vec2(z), z.vec2(y))),
            ("filey", xUp.select(z.vec2(x), x.vec2(z))),
            ("filez", xUp.select(y.mul(-1).vec2(x), x.vec2(y))),
        ]

        let fourChannels = self.type == "color4" || self.type == "vector4"
        var samples: [Node] = []
        for (fileInput, texcoord) in texcoords {
            let file = self.getChildByName(fileInput)
            let textureFile: TextureNode?
            if let file, !file.getValue().isEmpty {
                textureFile = file.getTexture()
            } else {
                textureFile = nil
            }
            let sample = ((textureFile) as TextureNode?).sampleTexture(
                uvNode: texcoord,
                compileContext: compileContext,
                fallback: textureDefault,
                addressModes: nil,
                defaultNode: textureDefault,
            )
            let colorSpaceAdjusted = (sample).applyTextureColorSpace(file: file)
            samples.append(fourChannels ? colorSpaceAdjusted : (colorSpaceAdjusted).toVec3Channels())
        }

        let absNormal = normal.normalize().abs()
        let weights = absNormal.div(absNormal.dot(Vector3Node(1, 1, 1))).pow(
            ConstNode(float: 1).div(blend.clamp(ConstNode(float: 0.03), ConstNode(float: 1)))
        )
        let normalizedWeights = weights.div(weights.dot(Vector3Node(1, 1, 1)))
        return samples[0].mul((normalizedWeights).elementNode(0))
            .add(samples[1].mul((normalizedWeights).elementNode(1)))
            .add(samples[2].mul((normalizedWeights).elementNode(2)))
    }
}

extension Node {
    fileprivate func normalMapNode(scale: Node) -> Node {
        let mapValue = (self).toVec3Channels()
        let decoded = mapValue.mul(2).sub(Vector3Node(1, 1, 1))
        let safeValue = mapValue.dot(mapValue).equal(ConstNode(float: 0)).select(decoded, Vector3Node(0, 0, 1))
        let normalScale = scale.vec2()
        let blended = AttributeNode(.tangent, nodeType: "vec3")
            .mul((safeValue).elementNode(0).mul((normalScale).elementNode(0)))
            .add(
                AttributeNode(.custom("bitangent"), nodeType: "vec3")
                    .mul((safeValue).elementNode(1).mul((normalScale).elementNode(1)))
            )
            .add(NormalNode(.local).mul((safeValue).elementNode(2)))
        return blended.normalize()
    }
}

extension MaterialXNode {
    fileprivate func compileHexTiledNormalMapNode(compileContext: MaterialXCompileContext, sampleNode: Node) -> Node {
        let normalMapNodeElement = compileContext.nodeLibrary["normalmap"]
        let strengthNode = (self).inputNode("strength")

        guard let normalMapNodeElement else {
            return (sampleNode.vec4(ConstNode(float: 1))).normalMapNode(scale: strengthNode)
        }

        var args: [Node?] = normalMapNodeElement.params.map { paramName in
            if paramName == "in" { return sampleNode }
            if paramName == "scale" { return strengthNode }
            return self.getNodeByName(paramName)
        }
        for index in args.indices where args[index] == nil {
            args[index] = ConstNode(float: 0)
        }
        let nodes = args.map { $0 ?? ConstNode(float: 0) }
        return normalMapNodeElement.nodeFunc(nodes, nil)
    }
}

extension MaterialXNode {
    fileprivate func getHextileLuminanceWeights(c0: Node, c1: Node, c2: Node) -> Node {
        let falloffContrast = (self).inputNode("falloffcontrast")
        var lumaCoeffs = (self).inputNode("lumacoeffs")
        let lumaCoeffsInput = self.getChildByName("lumacoeffs")
        if let lumaCoeffsInput, lumaCoeffsInput.isConst {
            let lumaCoeffValues = lumaCoeffsInput.getVector()
            if lumaCoeffValues.count == 3 {
                lumaCoeffs = ConstNode(float: lumaCoeffValues[0]).vec3(lumaCoeffValues[1], lumaCoeffValues[2])
            }
        }

        let falloffContrastWeight = falloffContrast.mul(0.5)
        return Vector3Node(1, 1, 1).mix(
            c0.dot(lumaCoeffs).vec3(c1.dot(lumaCoeffs), c2.dot(lumaCoeffs)),
            falloffContrastWeight.vec3(falloffContrastWeight, falloffContrastWeight),
        )
    }
}

extension MaterialXNode {
    fileprivate func compileHexTiledTextureNode(compileContext: MaterialXCompileContext, category: String) -> Node {
        guard let file = self.getChildByName("file") else {
            self.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message: "Texture node \"\(self.name ?? self.element)\" is missing required input \"file\".",
                nodeName: self.name,
            )
            if category == "hextilednormalmap" {
                return self.getNodeByName("normal") ?? NormalNode(.world).normalize()
            }
            return Vector4Node(0, 0, 0, 1)
        }

        guard let textureFile = file.getTexture() else {
            if category == "hextilednormalmap" {
                return self.getNodeByName("normal") ?? NormalNode(.world).normalize()
            }
            return Vector4Node(0, 0, 0, 1)
        }

        let uvNode = (self).inputNode("texcoord")
        let tiling = (self).inputNode("tiling")
        let rotation = (self).inputNode("rotation")
        let rotationRange = (self).inputNode("rotationrange")
        let scale = (self).inputNode("scale")
        let scaleRange = (self).inputNode("scalerange")
        let offset = (self).inputNode("offset")
        let offsetRange = (self).inputNode("offsetrange")
        let falloff = (self).inputNode("falloff")

        let transformedUv = compileContext.mxFromBottomLeftUvSpace(uvNode.mul(tiling))
        let tileData = compileContext.mxHextileCoord(
            transformedUv,
            rotation,
            rotationRange,
            scale,
            scaleRange,
            offset,
            offsetRange,
        )

        var sample0 = (textureFile).sampleTextureGradient(
            uvNode: tileData.coords[0],
            ddx: tileData.ddx[0],
            ddy: tileData.ddy[0],
        )
        var sample1 = (textureFile).sampleTextureGradient(
            uvNode: tileData.coords[1],
            ddx: tileData.ddx[1],
            ddy: tileData.ddy[1],
        )
        var sample2 = (textureFile).sampleTextureGradient(
            uvNode: tileData.coords[2],
            ddx: tileData.ddx[2],
            ddy: tileData.ddy[2],
        )
        let sample0Raw = sample0
        let sample1Raw = sample1
        let sample2Raw = sample2

        if let colorSpaceNode = file.getColorSpaceNode() {
            sample0 = colorSpaceNode(sample0)
            sample1 = colorSpaceNode(sample1)
            sample2 = colorSpaceNode(sample2)
        }

        let c0 = (sample0).toVec3Channels()
        let c1 = (sample1).toVec3Channels()
        let c2 = (sample2).toVec3Channels()
        let cw: Node
        if category == "hextilednormalmap" {
            cw = Vector3Node(1, 1, 1)
        } else {
            cw = (self).getHextileLuminanceWeights(c0: c0, c1: c1, c2: c2)
        }
        let blendWeights = compileContext.mxHextileComputeBlendWeights(cw, tileData.weights, falloff)
        let alphaWeights = compileContext.mxHextileComputeBlendWeights(
            Vector3Node(1, 1, 1),
            tileData.weights,
            falloff,
        )
        let blendedRgb = (blendWeights).elementNode(0).mul(c0)
            .add((blendWeights).elementNode(1).mul(c1))
            .add((blendWeights).elementNode(2).mul(c2))
        let blendedAlpha = (alphaWeights).elementNode(0).mul((sample0Raw).elementNode(3))
            .add((alphaWeights).elementNode(1).mul((sample1Raw).elementNode(3)))
            .add((alphaWeights).elementNode(2).mul((sample2Raw).elementNode(3)))
        let blended = blendedRgb.vec4(blendedAlpha)

        if category == "hextilednormalmap" {
            let flipGNode = self.getNodeByName("flip_g")
            var normalSample: Node = blended
            if let flipGNode {
                let flippedSample = (blended).elementNode(0).vec4(
                    ConstNode(float: 1).sub((blended).elementNode(1)),
                    (blended).elementNode(2),
                    (blended).elementNode(3),
                )
                normalSample = (flipGNode).toBooleanNode().select(flippedSample, blended)
            }
            return (self).compileHexTiledNormalMapNode(
                compileContext: compileContext,
                sampleNode: (normalSample).toVec3Channels(),
            )
        }

        return blended
    }
}

extension MaterialXNode {
    fileprivate func compileGltfTextureNode(compileContext: MaterialXCompileContext, category: String) -> Node {
        let inputs = (self).getTextureInputs(compileContext: compileContext)
        let file = inputs.file
        let uvNode = inputs.uvNode
        let textureFile = inputs.textureFile
        let addressModes = inputs.addressModes
        var transformedUv = uvNode
        let place2d = compileContext.nodeLibrary["place2d"]

        if let place2d {
            let pivot = (self).inputNode("pivot")
            let scale = (self).inputNode("scale")
            let rotate = (self).inputNode("rotate")
            let offset = (self).inputNode("offset")
            let operationorder = (self).inputNode("operationorder")
            transformedUv = place2d.nodeFunc(
                [
                    uvNode,
                    pivot,
                    Vector2Node(1, 1).div(scale),
                    rotate.mul(-1),
                    offset.mul(Vector2Node(-1, 1)),
                    operationorder,
                ],
                nil,
            )
        }

        let defaultInput = self.getNodeByName("default")
        let fallback: Node
        if self.type == "color3" || self.type == "vector3" {
            let defaultColor: Node = defaultInput ?? (Vector3Node(0, 0, 0) as Node)
            fallback = (defaultColor).elementNode(0).vec4(
                (defaultColor).elementNode(1),
                (defaultColor).elementNode(2),
                ConstNode(float: 1),
            )
        } else if self.type == "color4" || self.type == "vector4" {
            fallback = defaultInput ?? (Vector4Node(0, 0, 0, 1) as Node)
        } else {
            let defaultValue: Node = defaultInput ?? (ConstNode(float: 0) as Node)
            fallback = defaultValue.vec4(ConstNode(float: 0), ConstNode(float: 0), ConstNode(float: 1))
        }

        let node =
            (((textureFile) as TextureNode?).sampleTexture(
                uvNode: transformedUv,
                compileContext: compileContext,
                fallback: fallback,
                addressModes: addressModes,
                defaultNode: fallback,
            )).applyTextureColorSpace(file: file)

        if category == "gltf_normalmap" {
            let normalScale = (self).inputNode("scale")
            return (node).normalMapNode(scale: normalScale)
        }

        let factor = self.declaresInput("factor") ? self.getNodeByName("factor") : nil
        if let factor {
            if self.type == "color3" || self.type == "vector3" {
                return factor.mul((node).toVec3Channels())
            }
            return factor.mul(node)
        }
        return node
    }
}

extension MaterialXNode {
    fileprivate func compileGltfColorImageNode(out: String?, compileContext: MaterialXCompileContext) -> Node {
        let inputs = (self).getTextureInputs(compileContext: compileContext)
        let file = inputs.file
        let uvNode = inputs.uvNode
        let textureFile = inputs.textureFile
        let addressModes = inputs.addressModes
        var transformedUv = uvNode
        let place2d = compileContext.nodeLibrary["place2d"]

        if let place2d {
            let pivot = (self).inputNode("pivot")
            let scale = (self).inputNode("scale")
            let rotate = (self).inputNode("rotate")
            let offset = (self).inputNode("offset")
            let operationorder = ConstNode(int: 0)
            transformedUv = place2d.nodeFunc(
                [
                    uvNode,
                    pivot,
                    Vector2Node(1, 1).div(scale),
                    rotate.mul(-1),
                    offset.mul(Vector2Node(-1, 1)),
                    operationorder,
                ],
                nil,
            )
        }

        let defaultInput = (self).inputNode("default")
        let fallback: Node = defaultInput.vec4()
        let sampled = ((textureFile) as TextureNode?).sampleTexture(
            uvNode: transformedUv,
            compileContext: compileContext,
            fallback: fallback,
            addressModes: addressModes,
            defaultNode: fallback,
        )
        let converted = (sampled).applyTextureColorSpace(file: file)
        let color = (self).inputNode("color")
        let geomcolor = (self).inputNode("geomcolor")
        let modulated = converted.mul(color).mul(geomcolor)

        if out == "outa" {
            return (modulated).elementNode(3)
        }
        return (modulated).toVec3Channels()
    }
}

extension MaterialXNode {
    fileprivate func compileGltfAnisotropyImageNode(out: String?, compileContext: MaterialXCompileContext) -> Node {
        let inputs = (self).getTextureInputs(compileContext: compileContext)
        let uvNode = inputs.uvNode
        let textureFile = inputs.textureFile
        let addressModes = inputs.addressModes
        let defaultInput = (self).inputNode("default")
        let fallback = (defaultInput).elementNode(0).vec4(
            (defaultInput).elementNode(1),
            (defaultInput).elementNode(2),
            ConstNode(float: 1),
        )
        let sampled = ((textureFile) as TextureNode?).sampleTexture(
            uvNode: uvNode,
            compileContext: compileContext,
            fallback: fallback,
            addressModes: addressModes,
            defaultNode: fallback,
        )
        let anisotropyStrengthFactor = (self).inputNode("anisotropy_strength")
        let anisotropyRotationFactor = (self).inputNode("anisotropy_rotation")
        let encodedDirection = (sampled).elementNode(0).mul(2).sub(ConstNode(float: 1)).vec2(
            (sampled).elementNode(1).mul(2).sub(ConstNode(float: 1))
        )
        let textureRotation = (encodedDirection).elementNode(1).atan((encodedDirection).elementNode(0))
        let anisotropyStrengthOut = anisotropyStrengthFactor.mul((sampled).elementNode(2)).clamp(
            ConstNode(float: 0),
            ConstNode(float: 1),
        )
        let anisotropyRotationOut = anisotropyRotationFactor.add(textureRotation)

        if out == "anisotropy_rotation_out" {
            return anisotropyRotationOut
        }
        return anisotropyStrengthOut
    }
}

extension MaterialXNode {
    fileprivate func compileGltfIridescenceThicknessNode(compileContext: MaterialXCompileContext) -> Node {
        let inputs = (self).getTextureInputs(compileContext: compileContext)
        let uvNode = inputs.uvNode
        let textureFile = inputs.textureFile
        let addressModes = inputs.addressModes
        let fallback = Vector4Node(0, 0, 0, 1)
        let sampled = ((textureFile) as TextureNode?).sampleTexture(
            uvNode: uvNode,
            compileContext: compileContext,
            fallback: fallback,
            addressModes: addressModes,
            defaultNode: fallback,
        )
        let sampledThickness = (sampled).elementNode(0)
        let thicknessMin = (self).inputNode("thicknessMin")
        let thicknessMax = (self).inputNode("thicknessMax")
        return thicknessMin.add(sampledThickness.mul(thicknessMax.sub(thicknessMin)))
    }
}

// MARK: - Matrix node handlers

extension MaterialXNode {
    fileprivate func compileTransformMatrixNode() -> Node {
        let inputType = self.getNodeDefInputType("in")
        let matrixType = self.getNodeDefInputType("mat")
        let inNode = (self).inputNode("in")
        let matrixNode = (self).inputNode("mat")

        if inputType == "vector2" {
            let transformed = matrixNode.mul(
                (inNode).elementNode(0).vec3((inNode).elementNode(1), ConstNode(float: 1))
            )
            return (transformed).elementNode(0).vec2((transformed).elementNode(1))
        }

        if inputType == "vector3" && matrixType == "matrix33" {
            return matrixNode.mul(
                (inNode).elementNode(0).vec3((inNode).elementNode(1), (inNode).elementNode(2))
            )
        }

        if inputType == "vector3" {
            let transformed = matrixNode.mul(
                (inNode).elementNode(0).vec4((inNode).elementNode(1), (inNode).elementNode(2), ConstNode(float: 1))
            )
            return (transformed).elementNode(0).vec3((transformed).elementNode(1), (transformed).elementNode(2))
        }

        return matrixNode.mul(
            (inNode).elementNode(0).vec4((inNode).elementNode(1), (inNode).elementNode(2), (inNode).elementNode(3))
        )
    }
}
private final class MaterialXCompileRegistryMatrixConstructorNode: Node {
    private let columns: [Node]
    private let size: Int

    init(columns: [Node], size: Int) {
        self.columns = columns
        self.size = size
        super.init(size == 3 ? "mat3" : "mat4")
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        size == 3 ? "mat3" : "mat4"
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let columnType = size == 3 ? "vec3" : "vec4"
        let matrixType = size == 3 ? "float3x3" : "float4x4"
        let args = columns.map { builder.build($0, columnType) }
        return "\(matrixType)(\(args.joined(separator: ", ")))"
    }
}

extension MaterialXNode {
    fileprivate func compileCreateMatrixNode() -> Node {
        if self.type == "matrix44" {
            let vector3Input = self.getNodeDefInputType("in1") == "vector3"
            func toVec4Input(_ name: String, _ w: Float) -> Node {
                let input = (self).inputNode(name)
                if vector3Input {
                    return (input).elementNode(0).vec4(
                        (input).elementNode(1),
                        (input).elementNode(2),
                        ConstNode(float: w),
                    )
                }
                return input
            }
            let in1 = toVec4Input("in1", 0)
            let in2 = toVec4Input("in2", 0)
            let in3 = toVec4Input("in3", 0)
            let in4 = toVec4Input("in4", 1)
            return MaterialXCompileRegistryMatrixConstructorNode(
                columns: [in1, in2, in3, in4],
                size: 4,
            )
        }

        let in1 = (self).inputNode("in1")
        let in2 = (self).inputNode("in2")
        let in3 = (self).inputNode("in3")
        return MaterialXCompileRegistryMatrixConstructorNode(
            columns: [in1, in2, in3],
            size: 3,
        )
    }
}

extension Node {
    fileprivate func getMatrixElement(_ row: Int, _ column: Int) -> Node {
        ((self).elementNode(column)).elementNode(row)
    }
}

extension Node {
    fileprivate func determinant2(_ b: Node, _ c: Node, _ d: Node) -> Node {
        self.mul(d).sub(b.mul(c))
    }
}

extension Node {
    fileprivate func determinant3(
        _ m01: Node,
        _ m02: Node,
        _ m10: Node,
        _ m11: Node,
        _ m12: Node,
        _ m20: Node,
        _ m21: Node,
        _ m22: Node,
    ) -> Node {
        self.mul((m11).determinant2(m12, m21, m22))
            .sub(m01.mul((m10).determinant2(m12, m20, m22)))
            .add(m02.mul((m10).determinant2(m11, m20, m21)))
    }
}

extension Node {
    fileprivate func compileInvertMatrix3Node() -> Node {
        let m00 = (self).getMatrixElement(0, 0)
        let m01 = (self).getMatrixElement(0, 1)
        let m02 = (self).getMatrixElement(0, 2)
        let m10 = (self).getMatrixElement(1, 0)
        let m11 = (self).getMatrixElement(1, 1)
        let m12 = (self).getMatrixElement(1, 2)
        let m20 = (self).getMatrixElement(2, 0)
        let m21 = (self).getMatrixElement(2, 1)
        let m22 = (self).getMatrixElement(2, 2)

        let inv00 = (m11).determinant2(m12, m21, m22)
        let inv01 = (m02).determinant2(m01, m22, m21)
        let inv02 = (m01).determinant2(m02, m11, m12)
        let inv10 = (m12).determinant2(m10, m22, m20)
        let inv11 = (m00).determinant2(m02, m20, m22)
        let inv12 = (m02).determinant2(m00, m12, m10)
        let inv20 = (m10).determinant2(m11, m20, m21)
        let inv21 = (m01).determinant2(m00, m21, m20)
        let inv22 = (m00).determinant2(m01, m10, m11)
        let determinant = m00.mul(inv00).add(m01.mul(inv10)).add(m02.mul(inv20))

        return MaterialXCompileRegistryMatrixConstructorNode(
            columns: [
                inv00.div(determinant).vec3(inv10.div(determinant), inv20.div(determinant)),
                inv01.div(determinant).vec3(inv11.div(determinant), inv21.div(determinant)),
                inv02.div(determinant).vec3(inv12.div(determinant), inv22.div(determinant)),
            ],
            size: 3,
        )
    }
}

extension Node {
    fileprivate func compileInvertMatrix4Node() -> Node {
        var m: [[Node]] = []
        for row in 0..<4 {
            var matrixRow: [Node] = []
            for column in 0..<4 {
                matrixRow.append((self).getMatrixElement(row, column))
            }
            m.append(matrixRow)
        }

        func getMinor3(_ skipRow: Int, _ skipColumn: Int) -> Node {
            let rows = [0, 1, 2, 3].filter { $0 != skipRow }
            let columns = [0, 1, 2, 3].filter { $0 != skipColumn }
            return (m[rows[0]][columns[0]]).determinant3(
                m[rows[0]][columns[1]],
                m[rows[0]][columns[2]],
                m[rows[1]][columns[0]],
                m[rows[1]][columns[1]],
                m[rows[1]][columns[2]],
                m[rows[2]][columns[0]],
                m[rows[2]][columns[1]],
                m[rows[2]][columns[2]],
            )
        }

        var cofactors: [[Node]] = []
        for row in 0..<4 {
            var cofactorRow: [Node] = []
            for column in 0..<4 {
                let minor = getMinor3(row, column)
                cofactorRow.append((row + column) % 2 == 0 ? minor : minor.mul(-1))
            }
            cofactors.append(cofactorRow)
        }

        let determinant = m[0][0].mul(cofactors[0][0])
            .add(m[0][1].mul(cofactors[0][1]))
            .add(m[0][2].mul(cofactors[0][2]))
            .add(m[0][3].mul(cofactors[0][3]))
        var values: [Node] = []
        for column in 0..<4 {
            for row in 0..<4 {
                values.append(cofactors[column][row].div(determinant))
            }
        }
        let columns = [
            values[0].vec4(values[1], values[2], values[3]),
            values[4].vec4(values[5], values[6], values[7]),
            values[8].vec4(values[9], values[10], values[11]),
            values[12].vec4(values[13], values[14], values[15]),
        ]
        return MaterialXCompileRegistryMatrixConstructorNode(columns: columns, size: 4)
    }
}

extension Int {
    fileprivate func createMatrixNodeFromRowMajor(values: [Float]) -> Node {
        if self == 3 {
            guard values.count == 9 else { return Matrix3Node(Matrix3()) }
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
        guard values.count == 16 else { return Matrix4Node(Matrix4()) }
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

extension MaterialXNode {
    fileprivate func compileInvertMatrixNode(compileContext: MaterialXCompileContext) -> Node {
        let inInput = self.getChildByName("in")
        let matrixType = inInput?.type
        let isMatrixType = matrixType == "matrix33" || matrixType == "matrix44"

        if let inInput, inInput.isConst, isMatrixType, let matrixType {
            let size = matrixType == "matrix33" ? 3 : 4
            let identityValues =
                size == 3
                ? compileContext.identityMat3Values
                : compileContext.identityMat4Values
            let matrixValues = inInput.getVector()
            if let invertedValues = compileContext.invertConstantMatrixValues(matrixValues, size) {
                return (size).createMatrixNodeFromRowMajor(values: invertedValues)
            }
            self.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message: "Matrix input for \"\(self.name ?? self.element)\" is singular; using identity fallback.",
                nodeName: self.name,
            )
            return (size).createMatrixNodeFromRowMajor(values: identityValues)
        }

        let inNode = (self).inputNode("in")
        if isMatrixType {
            return matrixType == "matrix33"
                ? (inNode).compileInvertMatrix3Node()
                : (inNode).compileInvertMatrix4Node()
        }
        return inNode
    }
}

// MARK: - Registry
extension MaterialXCompileContext {
    /// Creates the default MaterialX compile handler registry.
    public static func makeCompileRegistry() -> [String: (
        @Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?
    )] {
        var registry: [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)] = [:]
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["convert"]) { nodeX, _, _ in
            (nodeX).compileConvertNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["constant"]) { nodeX, _, _ in
            (nodeX).compileConstantNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["artistic_ior"]) { nodeX, out, _ in
            (nodeX).compileArtisticIorNode(out: out)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["clamp"]) { nodeX, _, _ in
            (nodeX).compileClampNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["normalize"]) { nodeX, _, _ in
            (nodeX).compileNormalizeNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["range"]) { nodeX, _, _ in
            (nodeX).compileRangeNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["remap"]) { nodeX, _, _ in
            (nodeX).compileRemapNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["position"]) { nodeX, _, _ in
            (nodeX).compileSpaceInputNode(objectNode: PositionNode(.local), worldNode: PositionNode(.world))
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["normal"]) { nodeX, _, _ in
            (nodeX).compileNormalizedSpaceInputNode(objectNode: NormalNode(.local), worldNode: NormalNode(.world))
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["tangent"]) { nodeX, _, _ in
            (nodeX).compileNormalizedSpaceInputNode(
                objectNode: AttributeNode(.tangent, nodeType: "vec3"),
                worldNode: AttributeNode(.tangent, nodeType: "vec3"),
            )
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["bitangent"]) { nodeX, _, _ in
            (nodeX).compileNormalizedSpaceInputNode(
                objectNode: AttributeNode(.custom("bitangent"), nodeType: "vec3"),
                worldNode: AttributeNode(.custom("bitangent"), nodeType: "vec3"),
            )
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["texcoord"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileTexcoordNode(compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["geomcolor"]) { nodeX, _, _ in
            (nodeX).compileGeomColorNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["tiledimage"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileTiledImageNode(compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["image"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileImageLikeNode(compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["triplanarprojection"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileTriplanarProjectionNode(compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(
            &registry,
            ["hextiledimage", "hextilednormalmap"],
        ) { nodeX, _, compileContext in
            (nodeX).compileHexTiledTextureNode(compileContext: compileContext, category: nodeX.element)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["gltf_image", "gltf_normalmap"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileGltfTextureNode(compileContext: compileContext, category: nodeX.element)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["gltf_colorimage"]) {
            nodeX,
            out,
            compileContext in
            (nodeX).compileGltfColorImageNode(out: out, compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["gltf_anisotropy_image"]) {
            nodeX,
            out,
            compileContext in
            (nodeX).compileGltfAnisotropyImageNode(out: out, compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["gltf_iridescence_thickness"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileGltfIridescenceThicknessNode(compileContext: compileContext)
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["switch"]) { nodeX, _, _ in
            (nodeX).compileSwitchNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["transformmatrix"]) { nodeX, _, _ in
            (nodeX).compileTransformMatrixNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["creatematrix"]) { nodeX, _, _ in
            (nodeX).compileCreateMatrixNode()
        }
        MaterialXCompileRegistryPrivateSupport.registerCompileHandler(&registry, ["invertmatrix"]) {
            nodeX,
            _,
            compileContext in
            (nodeX).compileInvertMatrixNode(compileContext: compileContext)
        }
        return registry
    }
}
extension MaterialXNode {
    /// Compiles a MaterialX node through the registry, boolean conditionals, and node library.
    ///
    /// ```js
    /// const node = compileNodeFromRegistry( nodeX, out, compileContext );
    /// ```
    ///
    /// ```swift
    /// let node = (nodeX).compileNodeFromRegistry(out: out, compileContext: compileContext)
    /// ```
    public func compileNodeFromRegistry(out: String? = nil, compileContext: MaterialXCompileContext) -> Node? {
        if let handler = compileContext.compileRegistry[self.element] {
            return handler(self, out, compileContext)
        }

        if let booleanConditional = (self).compileBooleanConditionalNode() {
            return booleanConditional
        }

        guard let nodeElement = compileContext.nodeLibrary[self.element] else {
            return nil
        }

        let args = self.getNodesByNames(nodeElement.params)
        var nodes: [Node] = []
        nodes.reserveCapacity(args.count)
        for index in 0..<nodeElement.params.count {
            if index < args.count, let value = args[index] {
                nodes.append(value)
                continue
            }
            let paramName = nodeElement.params[index]
            self.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message:
                    "Missing input \"\(paramName)\" for node \"\(self.name ?? self.element)\" (\(self.element)) and no nodedef default. Using fallback 0.",
                nodeName: self.name,
            )
            nodes.append(ConstNode(float: 0))
        }

        return nodeElement.nodeFunc(nodes, nodeElement.usesNode ? self : nil)
    }
}

private enum MaterialXCompileRegistryPrivateSupport: Sendable {
    fileprivate static func registerCompileHandler(
        _ registry: inout [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)],
        _ categories: [String],
        _ handler: @escaping (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?),
    ) {
        for category in categories {
            registry[category] = handler
        }
    }
    fileprivate static func constantNumber(_ value: Any?) -> Float? {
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
