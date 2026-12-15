import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

// MARK: - Shared value helpers

private let materialXNodeLibraryBooleanOperators: Set<String> = [
    "&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">=",
]

extension Node {
    fileprivate func mxElementNode(_ index: Int) -> Node {
        let components = ["x", "y", "z", "w"]
        let safeIndex = Swift.max(0, Swift.min(index, components.count - 1))
        return SplitNode(self, components: components[safeIndex])
    }
}

extension Node {
    fileprivate func mxToVec3Channels() -> Node {
        (self).mxElementNode(0).vec3((self).mxElementNode(1), (self).mxElementNode(2))
    }
}

extension String {
    fileprivate func mxNormalizedTypeHint() -> String? {
        switch self {
        case "float": return "float"
        case "int", "integer": return "int"
        case "uint": return "uint"
        case "bool", "boolean": return "bool"
        case "vec2", "vector2": return "vec2"
        case "vec3", "vector3", "color", "color3": return "vec3"
        case "vec4", "vector4", "color4": return "vec4"
        case "mat3", "matrix33": return "mat3"
        case "mat4", "matrix44": return "mat4"
        case "string": return "string"
        default: return nil
        }
    }
}

extension Optional where Wrapped == Node {
    fileprivate func mxNodeTypeHint() -> String? {
        guard let self else { return nil }
        if let type = self.nodeType, let normalized = (type).mxNormalizedTypeHint() {
            return normalized
        }
        if let convert = self as? ConvertNode {
            let part = convert.convertTo.split(separator: "|").first.map(String.init) ?? convert.convertTo
            return (part).mxNormalizedTypeHint()
        }
        if let constant = self as? ConstNode {
            if constant.value is Bool { return "bool" }
            if constant.value is String { return "string" }
            if constant.value is Vector2 { return "vec2" }
            if constant.value is Vector3 || constant.value is Color { return "vec3" }
            if constant.value is Vector4 { return "vec4" }
        }
        if let split = self as? SplitNode {
            let count = split.components.count
            if count == 1 { return "float" }
            if count == 2 { return "vec2" }
            if count == 3 { return "vec3" }
            if count == 4 { return "vec4" }
        }
        if self is Vector2Node { return "vec2" }
        if self is Vector3Node || self is ColorNode { return "vec3" }
        if self is Vector4Node { return "vec4" }
        if self is UVNode { return "vec2" }
        if self is PositionNode || self is NormalNode { return "vec3" }
        return nil
    }
}

extension Optional where Wrapped == Node {
    fileprivate func mxNodeString() -> String? {
        guard let self else { return nil }
        if let constant = self as? ConstNode, let value = constant.value as? String {
            return value
        }
        if let convert = self as? ConvertNode {
            return ((convert.node) as Node?).mxNodeString()
        }
        return nil
    }
}

extension Node {
    fileprivate func mxToBoolean() -> Node {
        if let operatorNode = self as? OperatorNode,
            materialXNodeLibraryBooleanOperators.contains(operatorNode.op)
        {
            return self
        }
        if let type = self.nodeType, type != "node", type == "bool" { return self }
        if let convert = self as? ConvertNode, convert.convertTo.hasSuffix("bool") {
            return self
        }
        if let constant = self as? ConstNode {
            if let value = constant.value as? Bool { return ConstNode(bool: value) }
            if let value = constant.value as? String {
                let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                return ConstNode(bool: normalized == "true" || normalized == "1")
            }
            if let number = MaterialXNodeLibraryPrivateSupport.mxConstantNumber(constant.value) {
                return ConstNode(bool: number != 0)
            }
        }
        return self.notEqual(ConstNode(float: 0))
    }
}

extension Optional where Wrapped == Node {
    fileprivate func mxConstantInt() -> Int? {
        guard let self else { return nil }
        if let constant = self as? ConstNode,
            let value = MaterialXNodeLibraryPrivateSupport.mxConstantNumber(constant.value)
        {
            return Int(value)
        }
        if let convert = self as? ConvertNode {
            return ((convert.node) as Node?).mxConstantInt()
        }
        return nil
    }
}

extension Array where Element == Node {
    fileprivate func mxArg(_ index: Int) -> Node {
        index < self.count ? self[index] : ConstNode(float: 0)
    }
}

extension Array where Element == Node {
    fileprivate func mxArg(_ index: Int, _ fallback: Node) -> Node {
        index < self.count ? self[index] : fallback
    }
}

extension Array where Element == Node {
    fileprivate func mxStringArg(_ index: Int, fallback: String) -> String {
        guard index < self.count, let value = ((self[index]) as Node?).mxNodeString() else {
            return fallback
        }
        return value
    }
}

extension Optional where Wrapped == Node {
    fileprivate func mxTypeLike(_ types: Set<String>) -> Bool {
        guard let self, let hint = ((self) as Node?).mxNodeTypeHint() else { return false }
        return types.contains(hint)
    }
}

extension Optional where Wrapped == Node {
    fileprivate func mxIsVec4Like() -> Bool {
        ((self) as Node?).mxTypeLike(["vec4"])
    }
}

extension Optional where Wrapped == Node {
    fileprivate func mxIsVec3Like() -> Bool {
        ((self) as Node?).mxTypeLike(["vec3"])
    }
}

extension Node {
    fileprivate func mxModulo(_ in2: Node) -> Node {
        self.sub(in2.mul(self.div(in2).floor()))
    }
}

extension Node {
    fileprivate func mxIfGreater(_ value2: Node, _ in1: Node, _ in2: Node) -> Node {
        self.greaterThan(value2).select(in1, in2)
    }
}

extension Node {
    fileprivate func mxIfGreaterEq(_ value2: Node, _ in1: Node, _ in2: Node) -> Node {
        self.greaterThanEqual(value2).select(in1, in2)
    }
}

extension Node {
    fileprivate func mxIfEqual(_ value2: Node, _ in1: Node, _ in2: Node) -> Node {
        self.equal(value2).select(in1, in2)
    }
}

// MARK: - MaterialX operations

extension Node {
    fileprivate func mxRange(_ inLow: Node, _ inHigh: Node, _ outLow: Node, _ outHigh: Node, _ gamma: Node) -> Node {
        let inSpan = inHigh.sub(inLow).max(ConstNode(float: 1e-6))
        let normalized = self.sub(inLow).div(inSpan)
        let reciprocalGamma = ConstNode(float: 1).div(gamma)
        let gammaApplied = normalized.abs().pow(reciprocalGamma).mul(normalized.sign())
        return outLow.add(gammaApplied.mul(outHigh.sub(outLow)))
    }
}

extension Node {
    fileprivate func mxOpenPBRAnisotropy(_ anisotropy: Node) -> Node {
        let anisoInvert = ConstNode(float: 1).sub(anisotropy)
        let anisoInvertSq = anisoInvert.mul(anisoInvert)
        let denom = anisoInvertSq.add(ConstNode(float: 1))
        let fraction = ConstNode(float: 2).div(denom)
        let sqrtFraction = fraction.sqrt()
        let roughSq = self.mul(self)
        let alphaX = roughSq.mul(sqrtFraction)
        let alphaY = anisoInvert.mul(alphaX)
        return alphaX.vec2(alphaY)
    }
}

extension Node {
    fileprivate func mxCheckerboard(_ color2: Node, _ uvtiling: Node, _ uvoffset: Node, _ texcoord: Node) -> Node {
        let tiledUv = texcoord.mul(uvtiling).sub(uvoffset)
        let checkerdot = tiledUv.floor().dot(Vector2Node(1, 1))
        let checkerMix = (checkerdot).mxModulo(ConstNode(float: 2))
        return color2.mix(self, checkerMix)
    }
}

extension Node {
    fileprivate func mxCircle(_ center: Node, _ radius: Node) -> Node {
        let delta = self.sub(center)
        let distanceSquared = delta.dot(delta)
        let radiusSquared = radius.mul(radius)
        return (distanceSquared).mxIfGreater(radiusSquared, ConstNode(float: 0), ConstNode(float: 1))
    }
}

extension Node {
    fileprivate func mxNormalMap(_ scale: Node, _ normal: Node, _ tangent: Node, _ bitangent: Node) -> Node {
        let mapValue = (self).mxToVec3Channels()
        let decoded = mapValue.mul(2).sub(Vector3Node(1, 1, 1))
        let safeValue = mapValue.dot(mapValue).equal(0).select(Vector3Node(0, 0, 1), decoded)
        let normalScale = scale.vec2()
        let blended =
            tangent
            .mul((safeValue).mxElementNode(0).mul((normalScale).mxElementNode(0)))
            .add(bitangent.mul((safeValue).mxElementNode(1).mul((normalScale).mxElementNode(1))))
            .add(normal.mul((safeValue).mxElementNode(2)))
        return blended.normalize()
    }
}

extension Node {
    fileprivate func mxHeightToNormal(_ scale: Node, _ texcoord: Node) -> Node {
        let sobelScale = ConstNode(float: 1.0 / 16.0)
        let height = self.float()
        let uvNode = texcoord.vec2()
        let dHdS = height.dFdx().vec2(height.dFdy()).mul(scale.float()).mul(sobelScale)
        let dUdS = uvNode.x.dFdx().vec2(uvNode.x.dFdy())
        let dVdS = uvNode.y.dFdx().vec2(uvNode.y.dFdy())
        let tangent = (dUdS).mxElementNode(0).vec3((dVdS).mxElementNode(0), (dHdS).mxElementNode(0))
        let bitangent = (dUdS).mxElementNode(1).vec3((dVdS).mxElementNode(1), (dHdS).mxElementNode(1))
        var n = tangent.cross(bitangent)
        let invalid = n.dot(n).lessThan(ConstNode(float: 1e-12))
        n = invalid.select(Vector3Node(0, 0, 1), n)
        let mirrored = n.z.lessThan(ConstNode(float: 0))
        n = mirrored.select(n.mul(-1), n)
        return n.normalize().mul(0.5).add(0.5)
    }
}

extension Node {
    fileprivate func mxBump(_ scale: Node, _ normal: Node, _ tangent: Node, _ bitangent: Node) -> Node {
        ((self).mxHeightToNormal(ConstNode(float: 1), UVNode())).mxNormalMap(scale, normal, tangent, bitangent)
    }
}
private final class MXMatrix3FromMatrix4Node: Node {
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
private final class MXMatrix3ColumnsNode: Node {
    private let columns: [Node]

    init(_ columns: [Node]) {
        self.columns = columns
        super.init("mat3")
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String { "mat3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let args = columns.map { builder.build($0, "vec3") }
        return "float3x3(\(args.joined(separator: ", ")))"
    }
}

extension Node {
    fileprivate func mxTransformNormal(_ fromspace: String, _ tospace: String) -> Node {
        let from = MaterialXUtils.normalizeSpaceName(fromspace, fallback: "world")
        let to = MaterialXUtils.normalizeSpaceName(tospace, fallback: "world")
        let inNormal = self.vec3()
        if from == to { return inNormal.normalize() }
        if from == "object" && to == "world" {
            return inNormal.mul(ConvertNode(ModelNode(.normalMatrix), convertTo: "mat3")).normalize()
        }
        return inNormal.mul(MXMatrix3FromMatrix4Node(ModelNode(.worldMatrix))).normalize()
    }
}

extension Node {
    fileprivate func mxTransformVector(_ fromspace: String, _ tospace: String) -> Node {
        let from = MaterialXUtils.normalizeSpaceName(fromspace, fallback: "world")
        let to = MaterialXUtils.normalizeSpaceName(tospace, fallback: "world")
        let inVector = self.vec3()
        if from == to { return inVector }
        if from == "object" && to == "world" {
            return inVector.mul(MXMatrix3FromMatrix4Node(ModelNode(.worldMatrix)))
        }
        return inVector.mul(MXMatrix3FromMatrix4Node(ModelNode(.worldMatrix).inverse()))
    }
}

extension Node {
    fileprivate func mxTransformPoint(_ fromspace: String, _ tospace: String) -> Node {
        let from = MaterialXUtils.normalizeSpaceName(fromspace, fallback: "world")
        let to = MaterialXUtils.normalizeSpaceName(tospace, fallback: "world")
        let inPoint = self.vec3()
        if from == to { return inPoint }
        let point4 = inPoint.vec4(ConstNode(float: 1))
        let matrix = from == "object" && to == "world" ? ModelNode(.worldMatrix) : ModelNode(.worldMatrix).inverse()
        let transformed4 = matrix.mul(point4)
        return (transformed4).mxElementNode(0).vec3((transformed4).mxElementNode(1), (transformed4).mxElementNode(2))
    }
}

extension String {
    fileprivate func mxViewDirection() -> Node {
        let outputSpace = MaterialXUtils.normalizeSpaceName(self, fallback: "world")
        let worldDirection = PositionNode(.world).sub(CameraNode(.position)).normalize()
        if outputSpace == "world" { return worldDirection }
        return (worldDirection).mxTransformNormal("world", outputSpace)
    }
}

extension Node {
    fileprivate func mxHSVAdjust(_ amount: Node, _ nodeX: MaterialXNode?) -> Node {
        let hsv = (self.vec3()).mxRGBToHSV()
        let adjusted =
            hsv
            .add((amount).mxElementNode(0).vec3(ConstNode(float: 0), ConstNode(float: 0)))
            .mul(ConstNode(float: 1).vec3((amount).mxElementNode(1), (amount).mxElementNode(2)))
        let rgb = (adjusted).mxHSVToRGB()
        if nodeX?.type == "color4" {
            return rgb.vec4((self.vec4()).mxElementNode(3))
        }
        return rgb
    }
}

extension Node {
    fileprivate func mxFacingRatio(_ normal: Node, _ faceforward: Node, _ invert: Node) -> Node {
        let cosine = self.dot(normal)
        let facing = (faceforward).mxToBoolean().select(cosine.abs(), cosine.mul(-1))
        return (invert).mxToBoolean().select(ConstNode(float: 1).sub(facing), facing)
    }
}

extension Node {
    fileprivate func mxBlackbody() -> Node {
        let temperatureKelvin = self.clamp(ConstNode(float: 800), ConstNode(float: 25000))
        let t = ConstNode(float: 1000).div(temperatureKelvin)
        let t2 = t.mul(t)
        let t3 = t2.mul(t)
        let lowX = ConstNode(float: -0.2661239).mul(t3)
            .add(ConstNode(float: -0.234358).mul(t2))
            .add(ConstNode(float: 0.8776956).mul(t).add(ConstNode(float: 0.17991)))
        let highX = ConstNode(float: -3.0258469).mul(t3)
            .add(ConstNode(float: 2.1070379).mul(t2))
            .add(ConstNode(float: 0.2226347).mul(t).add(ConstNode(float: 0.24039)))
        let xc = (temperatureKelvin).mxIfGreaterEq(ConstNode(float: 4000), highX, lowX)
        let xc2 = xc.mul(xc)
        let xc3 = xc2.mul(xc)
        let ycLow = ConstNode(float: -1.1063814).mul(xc3)
            .add(ConstNode(float: -1.3481102).mul(xc2))
            .add(ConstNode(float: 2.18555832).mul(xc).add(ConstNode(float: -0.20219683)))
        let ycMid = ConstNode(float: -0.9549476).mul(xc3)
            .add(ConstNode(float: -1.37418593).mul(xc2))
            .add(ConstNode(float: 2.09137015).mul(xc).add(ConstNode(float: -0.16748867)))
        let ycHigh = ConstNode(float: 3.081758).mul(xc3)
            .add(ConstNode(float: -5.8733867).mul(xc2))
            .add(ConstNode(float: 3.75112997).mul(xc).add(ConstNode(float: -0.37001483)))
        let ycLowMid = (temperatureKelvin).mxIfGreaterEq(ConstNode(float: 2222), ycMid, ycLow)
        let yc = (temperatureKelvin).mxIfGreaterEq(ConstNode(float: 4000), ycHigh, ycLowMid)
        let safeYc = yc.max(ConstNode(float: 1e-6))
        let xyz = xc.div(safeYc).vec3(ConstNode(float: 1), ConstNode(float: 1).sub(xc).sub(yc).div(safeYc))
        let rgb = ConstNode(float: 3.2406).mul((xyz).mxElementNode(0))
            .add(ConstNode(float: -1.5372).mul((xyz).mxElementNode(1)))
            .add(ConstNode(float: -0.4986).mul((xyz).mxElementNode(2))).vec3(
                ConstNode(float: -0.9689).mul((xyz).mxElementNode(0))
                    .add(ConstNode(float: 1.8758).mul((xyz).mxElementNode(1)))
                    .add(ConstNode(float: 0.0415).mul((xyz).mxElementNode(2))),
                ConstNode(float: 0.0557).mul((xyz).mxElementNode(0))
                    .add(ConstNode(float: -0.204).mul((xyz).mxElementNode(1)))
                    .add(ConstNode(float: 1.057).mul((xyz).mxElementNode(2))),
            )
        let clampedRgb = rgb.max(Vector3Node(0, 0, 0))
        let validYcMask = yc.step(ConstNode(float: 1e-6))
        return Vector3Node(1, 1, 1).mix(clampedRgb, validYcMask)
    }
}

extension Node {
    fileprivate func mxUnpremult() -> Node {
        let alpha = (self).mxElementNode(3)
        let rgb = (self).mxToVec3Channels()
        let unpremultiplied = alpha.equal(0).select(rgb.div(alpha), rgb)
        return unpremultiplied.vec4(alpha)
    }
}

extension Node {
    fileprivate func mxColorCorrect(
        _ hue: Node,
        _ saturationAmount: Node,
        _ gamma: Node,
        _ lift: Node,
        _ gain: Node,
        _ contrast: Node,
        _ contrastPivot: Node,
        _ exposure: Node,
    ) -> Node {
        let rgbInput = (self).mxToVec3Channels()
        let hsv = (rgbInput).mxRGBToHSV()
        let hueAdjusted = (hsv.add(hue.vec3(ConstNode(float: 0), ConstNode(float: 0)))).mxHSVToRGB()
        let saturationAdjusted = (hueAdjusted).mxSaturation(saturationAmount)
        let gammaAdjusted = (saturationAdjusted).mxRange(
            ConstNode(float: 0),
            ConstNode(float: 1),
            ConstNode(float: 0),
            ConstNode(float: 1),
            gamma,
        )
        let liftApplied = gammaAdjusted.mul(ConstNode(float: 1).sub(lift)).add(lift)
        let gainApplied = liftApplied.mul(gain)
        let contrastApplied = (gainApplied).mxContrast(contrast, contrastPivot)
        let exposureApplied = contrastApplied.mul(ConstNode(float: 2).pow(exposure))
        let preserveAlpha = ((self) as Node?).mxIsVec4Like()
        if preserveAlpha {
            return exposureApplied.vec4((self).mxElementNode(3))
        }
        return exposureApplied
    }
}

extension Node {
    fileprivate func mxMinus(_ bg: Node, _ mixval: Node) -> Node {
        mixval.mul(bg.sub(self)).add(ConstNode(float: 1).sub(mixval).mul(bg))
    }
}

extension Node {
    fileprivate func mxDifference(_ bg: Node, _ mixval: Node) -> Node {
        mixval.mul(bg.sub(self).abs()).add(ConstNode(float: 1).sub(mixval).mul(bg))
    }
}

extension Node {
    fileprivate func mxScreen(_ bg: Node, _ mixval: Node) -> Node {
        let screened = ConstNode(float: 1).sub(ConstNode(float: 1).sub(self).mul(ConstNode(float: 1).sub(bg)))
        return bg.mix(screened, mixval)
    }
}

extension Node {
    fileprivate func mxOverlay(_ bg: Node, _ mixval: Node) -> Node {
        let lowBranch = ConstNode(float: 2).mul(self).mul(bg)
        let highBranch = ConstNode(float: 1).sub(
            ConstNode(float: 2).mul(ConstNode(float: 1).sub(self)).mul(ConstNode(float: 1).sub(bg))
        )
        let overlayed = lowBranch.mix(highBranch, bg.step(ConstNode(float: 0.5)))
        return bg.mix(overlayed, mixval)
    }
}

extension Node {
    fileprivate func mxBurnChannel(_ bg: Node, _ mixval: Node) -> Node {
        let vanishes = self.abs().lessThan(ConstNode(float: 1e-6))
        let divisor = vanishes.select(ConstNode(float: 1), self)
        let composed = mixval.mul(ConstNode(float: 1).sub(ConstNode(float: 1).sub(bg).div(divisor)))
            .add(ConstNode(float: 1).sub(mixval).mul(bg))
        return vanishes.select(ConstNode(float: 0), composed)
    }
}

extension Node {
    fileprivate func mxDodgeChannel(_ bg: Node, _ mixval: Node) -> Node {
        let vanishes = ConstNode(float: 1).sub(self).abs().lessThan(ConstNode(float: 1e-6))
        let divisor = vanishes.select(ConstNode(float: 1), ConstNode(float: 1).sub(self))
        let composed = mixval.mul(bg.div(divisor))
            .add(ConstNode(float: 1).sub(mixval).mul(bg))
        return vanishes.select(ConstNode(float: 0), composed)
    }
}

extension Node {
    fileprivate func mxBurn(_ bg: Node, _ mixval: Node) -> Node {
        MaterialXNodeLibraryPrivateSupport.mxApplyBlendByChannel({ $0.mxBurnChannel($1, $2) }, self, bg, mixval)
    }
}

extension Node {
    fileprivate func mxDodge(_ bg: Node, _ mixval: Node) -> Node {
        MaterialXNodeLibraryPrivateSupport.mxApplyBlendByChannel({ $0.mxDodgeChannel($1, $2) }, self, bg, mixval)
    }
}

extension Node {
    fileprivate func mxMixColor4(_ fg: Node, _ factor: Node) -> Node {
        (self).mxElementNode(0).mix((fg).mxElementNode(0), factor).vec4(
            (self).mxElementNode(1).mix((fg).mxElementNode(1), factor),
            (self).mxElementNode(2).mix((fg).mxElementNode(2), factor),
            (self).mxElementNode(3).mix((fg).mxElementNode(3), factor),
        )
    }
}

extension Node {
    fileprivate func mxSmoothStep(_ low: Node, _ high: Node) -> Node {
        let range = high.sub(low)
        let safeRange = range.abs().max(ConstNode(float: 1e-6))
        let t = self.sub(low).div(safeRange).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let hermite = t.mul(t).mul(ConstNode(float: 3).sub(ConstNode(float: 2).mul(t)))
        let fallback = self.step(high)
        let useFallback = low.step(high)
        return hermite.mix(fallback, useFallback)
    }
}

extension Node {
    fileprivate func mxSaturation(_ adjustment: Node, _ luminanceCoefficients: Node? = nil) -> Node {
        let coefficients = luminanceCoefficients ?? MaterialXNodeLibraryPrivateSupport.mxWorkingLuminanceCoefficients()
        let rgb = self.vec3()
        let luminance = rgb.dot(coefficients)
        return luminance.vec3().mix(rgb, adjustment).max(0.0)
    }
}

extension Node {
    fileprivate func mxContrast(_ amount: Node, _ pivot: Node) -> Node {
        self.float().sub(pivot).mul(amount).add(pivot)
    }
}

extension Node {
    fileprivate func mxSafepower(_ in2: Node) -> Node {
        let value = self.float()
        return value.abs().pow(in2).mul(value.sign())
    }
}

extension Node {
    fileprivate func mxInvert(_ amount: Node) -> Node {
        amount.sub(self)
    }
}

extension Node {
    fileprivate func mxRampSegment(
        _ color1: Node,
        _ color2: Node,
        _ interval1: Node,
        _ interval2: Node,
        _ interpolation: Node,
    ) -> Node {
        let linearClamped = self.clamp(interval1, interval2)
        let rangeSize = interval2.sub(interval1)
        let safeRange = rangeSize.max(ConstNode(float: 1e-6))
        let linearRemap = linearClamped.sub(interval1).div(safeRange)
        let smoothVal = (self).mxSmoothStep(interval1, interval2)
        let interpolationDistanceToLinear = interpolation.sub(ConstNode(float: 0)).abs()
        let useLinear = ConstNode(float: 1).sub(interpolationDistanceToLinear.step(ConstNode(float: 0.5)))
        let interpFactor = smoothVal.mix(linearRemap, useLinear)
        let mixedColor = (color1).mxMixColor4(color2, interpFactor)
        let stepColor = (color1).mxMixColor4(color2, self.step(interval2))
        let interpolationDistanceToStep = interpolation.sub(ConstNode(float: 2)).abs()
        let useStep = ConstNode(float: 1).sub(interpolationDistanceToStep.step(ConstNode(float: 0.5)))
        return (mixedColor).mxMixColor4(stepColor, useStep)
    }
}

extension Node {
    fileprivate func mxRampGradient(
        _ interval1: Node,
        _ interval2: Node,
        _ color1: Node,
        _ color2: Node,
        _ interpolation: Node,
        _ prevColor: Node,
        _ intervalNum: Node,
        _ numIntervals: Node,
    ) -> Node {
        let xFloat = self.float()
        let interval1Float = interval1.float()
        let interval2Float = interval2.float()
        let interpolationFloat = interpolation.float()
        let intervalNumFloat = intervalNum.float()
        let numIntervalsFloat = numIntervals.float()
        let interpolated = (xFloat).mxRampSegment(color1, color2, interval1Float, interval2Float, interpolationFloat)
        let withinInterval = (prevColor).mxMixColor4(
            interpolated,
            xFloat.step(interval1Float.add(ConstNode(float: 1e-6))),
        )
        return (withinInterval).mxMixColor4(prevColor, intervalNumFloat.step(numIntervalsFloat))
    }
}

extension Node {
    fileprivate func mxRamp(_ type: Node, _ interpolation: Node, _ numIntervals: Node, _ rest: [Node]) -> Node {
        let rampTypeFloat = type.float()
        let interpolationFloat = interpolation.float()
        let numIntervalsFloat = numIntervals.float()
        let clamped = self.clamp(Vector2Node(0, 0), Vector2Node(1, 1))
        let s = (clamped).mxElementNode(0)
        let t = (clamped).mxElementNode(1)
        let centeredS = s.sub(ConstNode(float: 0.5))
        let centeredT = t.sub(ConstNode(float: 0.5))
        let radialDist = centeredS.mul(centeredS).add(centeredT.mul(centeredT)).sqrt()
        let radialVal = radialDist.mul(ConstNode(float: 2)).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let circularAngle = (centeredT).mxAtan2(centeredS)
            .div(ConstNode(float: Float.pi * 2))
            .add(ConstNode(float: 0.5))
        let boxVal = centeredS.abs().max(centeredT.abs()).mul(ConstNode(float: 2)).clamp(
            ConstNode(float: 0),
            ConstNode(float: 1),
        )
        let typeDistanceToRadial = rampTypeFloat.sub(ConstNode(float: 1)).abs()
        let typeDistanceToCircular = rampTypeFloat.sub(ConstNode(float: 2)).abs()
        let typeDistanceToBox = rampTypeFloat.sub(ConstNode(float: 3)).abs()
        let useRadial = ConstNode(float: 1).sub(typeDistanceToRadial.step(ConstNode(float: 0.5)))
        let useCircular = ConstNode(float: 1).sub(typeDistanceToCircular.step(ConstNode(float: 0.5)))
        let useBox = ConstNode(float: 1).sub(typeDistanceToBox.step(ConstNode(float: 0.5)))
        let afterRadial = s.mix(radialVal, useRadial)
        let afterCircular = afterRadial.mix(circularAngle, useCircular)
        let rampX = afterCircular.mix(boxVal, useBox)

        var intervals: [Node] = []
        var colors: [Node] = []
        intervals.reserveCapacity(10)
        colors.reserveCapacity(10)
        for index in 0..<10 {
            let intervalInput = index * 2 < rest.count ? rest[index * 2] : nil
            let colorInput = index * 2 + 1 < rest.count ? rest[index * 2 + 1] : nil
            if let intervalInput {
                intervals.append(intervalInput)
            } else {
                intervals.append(ConstNode(float: index <= 1 ? Float(index) : 1))
            }
            if let colorInput {
                colors.append(colorInput)
            } else {
                let channel: Float = index == 0 ? 0 : 1
                colors.append(Vector4Node(channel, channel, channel, 1))
            }
        }

        var result = colors[0]
        for index in 0..<9 {
            let iv1 = intervals[index]
            let iv2 = intervals[index + 1]
            let c1 = colors[index]
            let c2 = colors[index + 1]
            let intNum = ConstNode(float: Float(index + 1))
            let interpolated = (rampX).mxRampSegment(c1, c2, iv1, iv2, interpolationFloat)
            let withinInterval = (result).mxMixColor4(interpolated, rampX.step(iv1.add(ConstNode(float: 1e-6))))
            result = (withinInterval).mxMixColor4(result, intNum.step(numIntervalsFloat))
        }
        return result
    }
}

extension Node {
    fileprivate func mxRampLR(_ valuer: Node, _ texcoord: Node) -> Node {
        self.mix(valuer, (texcoord).mxElementNode(0).clamp(ConstNode(float: 0), ConstNode(float: 1)))
    }
}

extension Node {
    fileprivate func mxRampTB(_ valuet: Node, _ texcoord: Node) -> Node {
        self.mix(valuet, (texcoord).mxElementNode(1).clamp(ConstNode(float: 0), ConstNode(float: 1)))
    }
}

extension Node {
    fileprivate func mxRamp4(_ valuetr: Node, _ valuebl: Node, _ valuebr: Node, _ texcoord: Node) -> Node {
        let u = (texcoord).mxElementNode(0).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let v = (texcoord).mxElementNode(1).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let top = self.mix(valuetr, u)
        let bottom = valuebl.mix(valuebr, u)
        return bottom.mix(top, v)
    }
}

extension Node {
    fileprivate func mxAAStep(_ value: Node) -> Node {
        let thresholdFloat = self.float()
        let valueFloat = value.float()
        let afwidth = valueFloat.dFdx().vec2(valueFloat.dFdy())
            .length()
            .mul(0.70710678118654757)
        return valueFloat.smoothstep(thresholdFloat.sub(afwidth), thresholdFloat.add(afwidth))
    }
}

extension Node {
    fileprivate func mxSplitLR(_ valuer: Node, _ center: Node, _ texcoord: Node) -> Node {
        self.mix(valuer, (center).mxAAStep((texcoord).mxElementNode(0)))
    }
}

extension Node {
    fileprivate func mxSplitTB(_ valuet: Node, _ center: Node, _ texcoord: Node) -> Node {
        self.mix(valuet, (center).mxAAStep((texcoord).mxElementNode(1)))
    }
}

extension Node {
    fileprivate func mxRotate2D(_ amount: Node) -> Node {
        let vector = self.vec2()
        let amountFloat = amount.float()
        let rotationRadians = amountFloat.mul(Float.pi / 180.0)
        let sa = rotationRadians.sin()
        let ca = rotationRadians.cos()
        let x = (vector).mxElementNode(0)
        let y = (vector).mxElementNode(1)
        return ca.mul(x).add(sa.mul(y)).vec2(ca.mul(y).sub(sa.mul(x)))
    }
}

extension Node {
    fileprivate func mxRotate3D(_ amount: Node, _ axis: Node) -> Node {
        let vector = self.vec3()
        let amountFloat = amount.float()
        let axisVector = axis.vec3()
        let normalizedAxis = axisVector.normalize()
        let rotationRadians = amountFloat.mul(Float.pi / 180.0)
        let s = rotationRadians.sin()
        let c = rotationRadians.cos()
        let oc = ConstNode(float: 1).sub(c)
        return vector.mul(c)
            .add(vector.cross(normalizedAxis).mul(s))
            .add(normalizedAxis.mul(normalizedAxis.dot(vector).mul(oc)))
    }
}

extension Node {
    fileprivate func mxPlace2D(
        _ pivot: Node,
        _ scale: Node,
        _ rotate: Node,
        _ offset: Node,
        _ operationorder: Node,
    ) -> Node {
        let centered = self.sub(pivot)
        let srt = (centered.div(scale)).mxRotate2D(rotate).sub(offset).add(pivot)
        let trs = (centered.sub(offset)).mxRotate2D(rotate).div(scale).add(pivot)
        return srt.mix(trs, operationorder.float().step(ConstNode(float: 0.5)))
    }
}

extension Node {
    fileprivate func mxAtan2(_ inx: Node) -> Node {
        self.atan(inx)
    }
}

extension Node {
    fileprivate func mxRandomFloat(_ minNode: Node, _ maxNode: Node, _ seed: Node, _ scale: Node) -> Node {
        let noise = (self.float().mul(scale).vec2(seed.float())).mxCellFloat2()
        return minNode.add(noise.mul(maxNode.sub(minNode))).clamp(minNode, maxNode)
    }
}

extension Node {
    fileprivate func mxRandomColor(
        _ hueLow: Node,
        _ hueHigh: Node,
        _ saturationLow: Node,
        _ saturationHigh: Node,
        _ brightnessLow: Node,
        _ brightnessHigh: Node,
        _ seed: Node,
    ) -> Node {
        func randomInRange(_ offset: Float, _ low: Node, _ high: Node) -> Node {
            let random = (self).mxRandomFloat(
                ConstNode(float: 0),
                ConstNode(float: 1),
                seed.float().add(ConstNode(float: offset)).ceil(),
                ConstNode(float: 4096),
            )
            return low.add(random.mul(high.sub(low)))
        }
        return
            (randomInRange(413.3, hueLow, hueHigh).vec3(
                randomInRange(1522.4, saturationLow, saturationHigh),
                randomInRange(1813.8, brightnessLow, brightnessHigh),
            )).mxHSVToRGB()
    }
}

extension Node {
    fileprivate func mxRGBToHSV() -> Node {
        MaterialXNodeLibraryPrivateSupport.mxRGBToHSVFunction().call(self)
    }
}

extension Node {
    fileprivate func mxHSVToRGB() -> Node {
        MaterialXNodeLibraryPrivateSupport.mxHSVToRGBFunction().call(self)
    }
}

extension Node {
    fileprivate func mxPerlinNoiseFloat(is3D: Bool) -> Node {
        if is3D {
            MaterialXNoiseNative.perlinFloat3D.call(self)
        } else {
            MaterialXNoiseNative.perlinFloat2D.call(self)
        }
    }
}

extension Node {
    fileprivate func mxPerlinNoiseVec3(is3D: Bool) -> Node {
        if is3D {
            MaterialXNoiseNative.perlinVec3_3D.call(self)
        } else {
            MaterialXNoiseNative.perlinVec3_2D.call(self)
        }
    }
}

extension Node {
    fileprivate func mxPerlinNoiseVec4(is3D: Bool) -> Node {
        if is3D {
            MaterialXNoiseNative.perlinVec4_3D.call(self)
        } else {
            MaterialXNoiseNative.perlinVec4_2D.call(self)
        }
    }
}

extension Node {
    fileprivate func mxNoiseFloat(_ amplitude: Node, _ pivot: Node, is3D: Bool) -> Node {
        let noise = (self).mxPerlinNoiseFloat(is3D: is3D)
        return noise.mul(amplitude).add(pivot)
    }
}

extension Node {
    fileprivate func mxNoiseVec3(_ amplitude: Node, _ pivot: Node, is3D: Bool) -> Node {
        let noise = (self).mxPerlinNoiseVec3(is3D: is3D)
        return noise.mul(amplitude.vec3()).add(pivot)
    }
}

extension Node {
    fileprivate func mxNoiseVec4(_ amplitude: Node, _ pivot: Node, is3D: Bool) -> Node {
        let noise = (self).mxPerlinNoiseVec4(is3D: is3D)
        return noise.mul(amplitude.vec4()).add(pivot)
    }
}

extension Node {
    fileprivate func mxCellFloat(is3D: Bool) -> Node {
        if is3D {
            MaterialXNoiseNative.cellFloat3D.call(self)
        } else {
            MaterialXNoiseNative.cellFloat2D.call(self)
        }
    }
}

extension Node {
    fileprivate func mxCellVec3(is3D: Bool) -> Node {
        if is3D {
            MaterialXNoiseNative.cellVec3_3D.call(self)
        } else {
            MaterialXNoiseNative.cellVec3_2D.call(self)
        }
    }
}

extension Node {
    fileprivate func mxCellFloat2() -> Node {
        MaterialXNoiseNative.cellFloat2D.call(self)
    }
}

extension Node {
    fileprivate func mxFractalNoiseFloat(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
        is3D: Bool,
    ) -> Node {
        if is3D {
            return MaterialXNoiseNative.fractalFloat3D.call(self, octaves, lacunarity, diminish, amplitude)
        }
        return MaterialXNoiseNative.fractalFloat2D.call(self, octaves, lacunarity, diminish, amplitude)
    }
}

extension Node {
    fileprivate func mxFractalNoiseVec2_3D(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
    ) -> Node {
        MaterialXNoiseNative.fractalVec2_3D.call(self, octaves, lacunarity, diminish, amplitude)
    }
}

extension Node {
    fileprivate func mxFractalNoiseVec3(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
        is3D: Bool,
    ) -> Node {
        if is3D {
            return MaterialXNoiseNative.fractalVec3_3D.call(self, octaves, lacunarity, diminish, amplitude)
        }
        return MaterialXNoiseNative.fractalVec3_2D.call(self, octaves, lacunarity, diminish, amplitude)
    }
}

extension Node {
    fileprivate func mxFractalNoiseVec4_3D(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
    ) -> Node {
        MaterialXNoiseNative.fractalVec4_3D.call(self, octaves, lacunarity, diminish, amplitude)
    }
}

extension Node {
    fileprivate func mxFractalNoiseFloatMaterialX2D(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
    ) -> Node {
        MaterialXNoiseNative.fractalFloat2D.call(
            self,
            octaves,
            lacunarity,
            diminish,
            amplitude.float(),
        )
    }
}

extension Node {
    fileprivate func mxFractalNoiseVec3MaterialX2D(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
    ) -> Node {
        MaterialXNoiseNative.fractalVec3_2D.call(
            self,
            octaves,
            lacunarity,
            diminish,
            amplitude.vec3(),
        )
    }
}

extension Optional where Wrapped == MaterialXNode {
    fileprivate func mxUsesVec2Noise() -> Bool {
        self?.type == "vector2"
    }
}

extension Optional where Wrapped == MaterialXNode {
    fileprivate func mxUsesVec3Noise() -> Bool {
        self?.type == "vector3" || self?.type == "color3"
    }
}

extension Optional where Wrapped == MaterialXNode {
    fileprivate func mxUsesVec4Noise() -> Bool {
        self?.type == "vector4" || self?.type == "color4"
    }
}

extension Node {
    fileprivate func mxNoiseDimensionIs3D(nodeX: MaterialXNode?) -> Bool {
        if let hint = ((self) as Node?).mxNodeTypeHint() {
            return hint == "vec3"
        }
        return nodeX?.element == "noise3d"
    }
}

extension Node {
    fileprivate func mxNoiseMaterialX(_ amplitude: Node, _ pivot: Node, _ nodeX: MaterialXNode?) -> Node {
        let is3D = (self).mxNoiseDimensionIs3D(nodeX: nodeX)
        if ((nodeX) as MaterialXNode?).mxUsesVec4Noise() {
            return (self).mxNoiseVec4(amplitude.vec4(), pivot, is3D: is3D)
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec3Noise() {
            return (self).mxNoiseVec3(amplitude, pivot, is3D: is3D)
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec2Noise() {
            let noise = (self).mxNoiseVec3(ConstNode(float: 1), ConstNode(float: 0), is3D: is3D)
            return (noise).mxElementNode(0).vec2((noise).mxElementNode(1))
                .mul(amplitude.vec2())
                .add(pivot)
        }
        return (self).mxNoiseFloat(amplitude, pivot, is3D: is3D)
    }
}

extension Node {
    fileprivate func mxFractalNoiseMaterialX2D(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
        _ nodeX: MaterialXNode?,
    ) -> Node {
        if ((nodeX) as MaterialXNode?).mxUsesVec4Noise() {
            let noise = (self).mxFractalNoiseVec3MaterialX2D(octaves, lacunarity, diminish, Vector3Node(1, 1, 1)).vec4(
                (self.add(MaterialXNodeLibraryPrivateSupport.mxFractalOffset2D())).mxFractalNoiseFloatMaterialX2D(
                    octaves,
                    lacunarity,
                    diminish,
                    ConstNode(float: 1),
                )
            )
            return noise.mul(amplitude.vec4())
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec3Noise() {
            return (self).mxFractalNoiseVec3MaterialX2D(octaves, lacunarity, diminish, amplitude)
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec2Noise() {
            let noise = (self).mxFractalNoiseFloatMaterialX2D(octaves, lacunarity, diminish, ConstNode(float: 1)).vec2(
                (self.add(MaterialXNodeLibraryPrivateSupport.mxFractalOffset2D())).mxFractalNoiseFloatMaterialX2D(
                    octaves,
                    lacunarity,
                    diminish,
                    ConstNode(float: 1),
                )
            )
            return noise.mul(amplitude.vec2())
        }
        return (self).mxFractalNoiseFloatMaterialX2D(octaves, lacunarity, diminish, amplitude)
    }
}

extension Node {
    fileprivate func mxFractalNoiseMaterialX3D(
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ amplitude: Node,
        _ nodeX: MaterialXNode?,
    ) -> Node {
        if ((nodeX) as MaterialXNode?).mxUsesVec4Noise() {
            return (self).mxFractalNoiseVec4_3D(octaves, lacunarity, diminish, amplitude.vec4())
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec3Noise() {
            return (self).mxFractalNoiseVec3(octaves, lacunarity, diminish, amplitude.vec3(), is3D: true)
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec2Noise() {
            return (self).mxFractalNoiseVec2_3D(octaves, lacunarity, diminish, amplitude.vec2())
        }
        return (self).mxFractalNoiseFloat(octaves, lacunarity, diminish, amplitude, is3D: true)
    }
}

extension Node {
    fileprivate func mxRandomFloatMaterialX(
        _ minNode: Node,
        _ maxNode: Node,
        _ seed: Node,
        _ nodeX: MaterialXNode?,
    ) -> Node {
        let input = nodeX?.getChildByName("in")
        let scale: Node = input?.type == "integer" ? ConstNode(float: 1) : ConstNode(float: 4096)
        return (self).mxRandomFloat(minNode, maxNode, seed, scale)
    }
}

extension Node {
    fileprivate func mxCellNoiseMaterialX(_ nodeX: MaterialXNode?) -> Node {
        let use3D: Bool
        if let hint = ((self) as Node?).mxNodeTypeHint() {
            use3D = hint == "vec3"
        } else {
            use3D = nodeX?.element == "cellnoise3d"
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec3Noise() {
            return (self).mxCellVec3(is3D: use3D)
        }
        return (self).mxCellFloat(is3D: use3D)
    }
}

extension Node {
    fileprivate func mxWorleyNoiseVec2Style(_ jitter: Node, _ style: Node, is3D: Bool) -> Node {
        let result: Node
        if is3D {
            result = MaterialXNoiseNative.worleyVec3Style3D.call(
                self,
                jitter,
                style,
                ConstNode(float: 0),
            )
        } else {
            result = MaterialXNoiseNative.worleyVec3Style2D.call(
                self,
                jitter,
                style,
                ConstNode(float: 0),
            )
        }
        return (result).mxElementNode(0).vec2((result).mxElementNode(1))
    }
}

extension Node {
    fileprivate func mxWorleyNoiseMaterialX(
        _ jitter: Node,
        _ style: Node,
        _ nodeX: MaterialXNode?,
        is3D: Bool,
    ) -> Node {
        if ((nodeX) as MaterialXNode?).mxUsesVec3Noise() {
            if is3D {
                return MaterialXNoiseNative.worleyVec3Style3D.call(
                    self,
                    jitter,
                    style,
                    ConstNode(float: 0),
                )
            }
            return MaterialXNoiseNative.worleyVec3Style2D.call(
                self,
                jitter,
                style,
                ConstNode(float: 0),
            )
        }
        if ((nodeX) as MaterialXNode?).mxUsesVec2Noise() {
            return (self).mxWorleyNoiseVec2Style(jitter, style, is3D: is3D)
        }
        if is3D {
            return MaterialXNoiseNative.worleyFloat3D.call(self, jitter, style)
        }
        return MaterialXNoiseNative.worleyFloat2D.call(self, jitter, style)
    }
}

extension Node {
    fileprivate func mxUnifiedNoise2D(
        _ texcoord: Node,
        _ freq: Node,
        _ offset: Node,
        _ jitter: Node,
        _ outmin: Node,
        _ outmax: Node,
        _ clampoutput: Node,
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ style: Node,
    ) -> Node {
        let applyFreq = texcoord.mul(freq)
        let applyOffset = applyFreq.add(offset)
        let cellJitterMult = jitter.sub(ConstNode(float: 1)).mul(ConstNode(float: 90000))
        let applyCellJitter = (applyOffset).mxRotate2D(cellJitterMult)
        let fractalInput = (applyOffset).mxElementNode(0).vec3((applyOffset).mxElementNode(1), cellJitterMult)
        let perlin = (applyCellJitter).mxNoiseFloat(ConstNode(float: 0.5), ConstNode(float: 0.5), is3D: false)
        let cell = (applyCellJitter).mxCellFloat2()
        let worley = MaterialXNoiseNative.worleyFloat2D.call(applyOffset, jitter, style)
        let fractal = MaterialXNoiseNative.fractalFloat3D.call(
            fractalInput,
            octaves,
            lacunarity,
            diminish,
            ConstNode(float: 1),
        )
        var result: Node = ConstNode(float: 0)
        result = self.equal(0).select(perlin, result)
        result = self.equal(1).select(cell, result)
        result = self.equal(2).select(worley, result)
        result = self.equal(3).select(fractal, result)
        let ranged = outmin.add(result.mul(outmax.sub(outmin)))
        let clamped = ranged.clamp(outmin, outmax)
        return clampoutput.float().equal(1).select(clamped, ranged)
    }
}

extension Node {
    fileprivate func mxUnifiedNoise3D(
        _ position: Node,
        _ freq: Node,
        _ offset: Node,
        _ jitter: Node,
        _ outmin: Node,
        _ outmax: Node,
        _ clampoutput: Node,
        _ octaves: Node,
        _ lacunarity: Node,
        _ diminish: Node,
        _ style: Node,
    ) -> Node {
        let applyFreq = position.mul(freq)
        let applyOffset = applyFreq.add(offset)
        let cellJitterMult = jitter.sub(ConstNode(float: 1)).mul(ConstNode(float: 90000))
        let applyCellJitter = (applyOffset).mxRotate3D(cellJitterMult, Vector3Node(0.1, 1, 0))
        let perlin = (applyCellJitter).mxNoiseFloat(ConstNode(float: 0.5), ConstNode(float: 0.5), is3D: true)
        let cell = MaterialXNoiseNative.cellFloat3D.call(applyCellJitter)
        let worley = MaterialXNoiseNative.worleyFloat3D.call(applyOffset, jitter, style)
        let fractal = MaterialXNoiseNative.fractalFloat3D.call(
            applyCellJitter,
            octaves,
            lacunarity,
            diminish,
            ConstNode(float: 1),
        )
        var result: Node = perlin
        result = self.equal(1).select(cell, result)
        result = self.equal(2).select(worley, result)
        result = self.equal(3).select(fractal, result)
        let ranged = outmin.add(result.mul(outmax.sub(outmin)))
        let clamped = ranged.clamp(outmin, outmax)
        return clampoutput.float().equal(1).select(clamped, ranged)
    }
}

// MARK: - Native noise functions
private enum MXTimers: Sendable {
    static func time() -> Node {
        let node = UniformNode(Float(0), nodeType: "float", group: UniformGroups.render)
        node.onRenderUpdate { [weak node] frame in node?.value = frame.time }
        return node
    }

    static func frame() -> Node {
        let node = UniformNode(Float(0), nodeType: "float", group: UniformGroups.render)
        node.onRenderUpdate { [weak node] frame in node?.value = Float(frame.frameId) }
        return node
    }
}
private enum MaterialXNoiseNative: Sendable {
    private static let hashCode: String = """
        uint {name}_rotl32(uint x, int k) {
            return (x << uint(k)) | (x >> uint(32 - k));
        }
        uint {name}_bjmix(uint a, uint b, uint c) {
            a -= c; a ^= {name}_rotl32(c, 4);
            c += b; b -= a; b ^= {name}_rotl32(a, 6);
            a += c; c -= b; c ^= {name}_rotl32(b, 8);
            b += a; a -= c; a ^= {name}_rotl32(c, 16);
            c += b; b -= a; b ^= {name}_rotl32(a, 19);
            a += c; c -= b; c ^= {name}_rotl32(b, 4);
            b += a;
            return uint3(a, b, c);
        }
        uint {name}_bjfinal(uint a, uint b, uint c) {
            c ^= b; c -= {name}_rotl32(b, 14);
            a ^= c; a -= {name}_rotl32(c, 11);
            b ^= a; b -= {name}_rotl32(a, 25);
            c ^= b; c -= {name}_rotl32(b, 16);
            a ^= c; a -= {name}_rotl32(c, 4);
            b ^= a; b -= {name}_rotl32(a, 14);
            c ^= b; c -= {name}_rotl32(b, 24);
            return c;
        }
        uint {name}_hash1(int x) {
            uint seed = 0xdeadbeefu + 4u + 13u;
            return {name}_bjfinal(seed + uint(x), seed, seed);
        }
        uint {name}_hash2(int x, int y) {
            uint seed = 0xdeadbeefu + 8u + 13u;
            return {name}_bjfinal(seed + uint(x), seed + uint(y), seed);
        }
        uint {name}_hash3(int x, int y, int z) {
            uint seed = 0xdeadbeefu + 12u + 13u;
            return {name}_bjfinal(seed + uint(x), seed + uint(y), seed + uint(z));
        }
        uint {name}_hash4(int x, int y, int z, int w) {
            uint seed = 0xdeadbeefu + 16u + 13u;
            uint3 mixed = {name}_bjmix(seed + uint(x), seed + uint(y), seed + uint(z));
            return {name}_bjfinal(mixed.x + uint(w), mixed.y, mixed.z);
        }
        float {name}_bits01(uint bits) {
            return float(bits) / float(0xffffffffu);
        }
        """

    private static let perlinCode: String = """
        float {name}_fade(float t) {
            return t * t * t * (t * (t * 6.0f - 15.0f) + 10.0f);
        }
        float {name}_grad2(uint h, float x, float y) {
            uint masked = h & 7u;
            float u = (masked < 4u) ? x : y;
            float v = 2.0f * ((masked < 4u) ? y : x);
            return ((masked & 1u) != 0u ? -u : u) + ((masked & 2u) != 0u ? -v : v);
        }
        float {name}_grad3(uint h, float x, float y, float z) {
            uint masked = h & 15u;
            float u = (masked < 8u) ? x : y;
            float v = (masked < 4u) ? y : (((masked == 12u) || (masked == 14u)) ? x : z);
            return ((masked & 1u) != 0u ? -u : u) + ((masked & 2u) != 0u ? -v : v);
        }
        uint3 {name}_hashvec2(int x, int y) {
            uint h = {name}_hash2(x, y);
            return uint3(h & 0xFFu, (h >> 8) & 0xFFu, (h >> 16) & 0xFFu);
        }
        uint3 {name}_hashvec3(int x, int y, int z) {
            uint h = {name}_hash3(x, y, z);
            return uint3(h & 0xFFu, (h >> 8) & 0xFFu, (h >> 16) & 0xFFu);
        }
        float3 {name}_gradvec2(uint3 h, float x, float y) {
            return float3(
                {name}_grad2(h.x, x, y),
                {name}_grad2(h.y, x, y),
                {name}_grad2(h.z, x, y)
            );
        }
        float3 {name}_gradvec3(uint3 h, float x, float y, float z) {
            return float3(
                {name}_grad3(h.x, x, y, z),
                {name}_grad3(h.y, x, y, z),
                {name}_grad3(h.z, x, y, z)
            );
        }
        float {name}_p1_2(float2 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float a = {name}_grad2({name}_hash2(X, Y), fx, fy);
            float b = {name}_grad2({name}_hash2(X + 1, Y), fx - 1.0f, fy);
            float c = {name}_grad2({name}_hash2(X, Y + 1), fx, fy - 1.0f);
            float d = {name}_grad2({name}_hash2(X + 1, Y + 1), fx - 1.0f, fy - 1.0f);
            float result = mix(mix(a, b, u), mix(c, d, u), v);
            return 0.6616f * result;
        }
        float {name}_p1_3(float3 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            int Z = int(floor(p.z));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float fz = p.z - float(Z);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float w = {name}_fade(fz);
            float v000 = {name}_grad3({name}_hash3(X, Y, Z), fx, fy, fz);
            float v100 = {name}_grad3({name}_hash3(X + 1, Y, Z), fx - 1.0f, fy, fz);
            float v010 = {name}_grad3({name}_hash3(X, Y + 1, Z), fx, fy - 1.0f, fz);
            float v110 = {name}_grad3({name}_hash3(X + 1, Y + 1, Z), fx - 1.0f, fy - 1.0f, fz);
            float v001 = {name}_grad3({name}_hash3(X, Y, Z + 1), fx, fy, fz - 1.0f);
            float v101 = {name}_grad3({name}_hash3(X + 1, Y, Z + 1), fx - 1.0f, fy, fz - 1.0f);
            float v011 = {name}_grad3({name}_hash3(X, Y + 1, Z + 1), fx, fy - 1.0f, fz - 1.0f);
            float v111 = {name}_grad3({name}_hash3(X + 1, Y + 1, Z + 1), fx - 1.0f, fy - 1.0f, fz - 1.0f);
            float result = mix(
                mix(mix(v000, v100, u), mix(v010, v110, u), v),
                mix(mix(v001, v101, u), mix(v011, v111, u), v),
                w
            );
            return 0.9820f * result;
        }
        float3 {name}_p3_2(float2 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float3 a = {name}_gradvec2({name}_hashvec2(X, Y), fx, fy);
            float3 b = {name}_gradvec2({name}_hashvec2(X + 1, Y), fx - 1.0f, fy);
            float3 c = {name}_gradvec2({name}_hashvec2(X, Y + 1), fx, fy - 1.0f);
            float3 d = {name}_gradvec2({name}_hashvec2(X + 1, Y + 1), fx - 1.0f, fy - 1.0f);
            float3 result = mix(mix(a, b, float3(u)), mix(c, d, float3(u)), float3(v));
            return 0.6616f * result;
        }
        float3 {name}_p3_3(float3 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            int Z = int(floor(p.z));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float fz = p.z - float(Z);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float w = {name}_fade(fz);
            float3 v000 = {name}_gradvec3({name}_hashvec3(X, Y, Z), fx, fy, fz);
            float3 v100 = {name}_gradvec3({name}_hashvec3(X + 1, Y, Z), fx - 1.0f, fy, fz);
            float3 v010 = {name}_gradvec3({name}_hashvec3(X, Y + 1, Z), fx, fy - 1.0f, fz);
            float3 v110 = {name}_gradvec3({name}_hashvec3(X + 1, Y + 1, Z), fx - 1.0f, fy - 1.0f, fz);
            float3 v001 = {name}_gradvec3({name}_hashvec3(X, Y, Z + 1), fx, fy, fz - 1.0f);
            float3 v101 = {name}_gradvec3({name}_hashvec3(X + 1, Y, Z + 1), fx - 1.0f, fy, fz - 1.0f);
            float3 v011 = {name}_gradvec3({name}_hashvec3(X, Y + 1, Z + 1), fx, fy - 1.0f, fz - 1.0f);
            float3 v111 = {name}_gradvec3({name}_hashvec3(X + 1, Y + 1, Z + 1), fx - 1.0f, fy - 1.0f, fz - 1.0f);
            float3 result = mix(
                mix(mix(v000, v100, float3(u)), mix(v010, v110, float3(u)), float3(v)),
                mix(mix(v001, v101, float3(u)), mix(v011, v111, float3(u)), float3(v)),
                float3(w)
            );
            return 0.9820f * result;
        }
        """

    private static let perlinHelpers: String = hashCode + "\n" + perlinCode

    nonisolated(unsafe) static let perlinFloat2D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_float",
        inputs: [("p", "vec2")],
        returnType: "float",
        code: perlinHelpers + "\nfloat {name}(float2 p) { return {name}_p1_2(p); }",
    )

    nonisolated(unsafe) static let perlinFloat3D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_float",
        inputs: [("p", "vec3")],
        returnType: "float",
        code: perlinHelpers + "\nfloat {name}(float3 p) { return {name}_p1_3(p); }",
    )

    nonisolated(unsafe) static let perlinVec3_2D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec3",
        inputs: [("p", "vec2")],
        returnType: "vec3",
        code: perlinHelpers + "\nfloat3 {name}(float2 p) { return {name}_p3_2(p); }",
    )

    nonisolated(unsafe) static let perlinVec3_3D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec3",
        inputs: [("p", "vec3")],
        returnType: "vec3",
        code: perlinHelpers + "\nfloat3 {name}(float3 p) { return {name}_p3_3(p); }",
    )

    nonisolated(unsafe) static let perlinVec4_2D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec4",
        inputs: [("p", "vec2")],
        returnType: "vec4",
        code: perlinHelpers + """
            float4 {name}(float2 p) {
                return float4({name}_p3_2(p), {name}_p1_2(p + float2(19.0f, 73.0f)));
            }
            """,
    )

    nonisolated(unsafe) static let perlinVec4_3D: FunctionNode = FunctionNode.native(
        "mx_perlin_noise_vec4",
        inputs: [("p", "vec3")],
        returnType: "vec4",
        code: perlinHelpers + """
            float4 {name}(float3 p) {
                return float4({name}_p3_3(p), {name}_p1_3(p + float3(19.0f, 73.0f, 29.0f)));
            }
            """,
    )

    nonisolated(unsafe) static let fractalFloat2D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_float_2d",
        inputs: [
            ("p", "vec2"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "float"),
        ],
        returnType: "float",
        code: perlinHelpers + """
            float {name}(float2 p, int octaves, float lacunarity, float diminish, float amplitude) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_2(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    nonisolated(unsafe) static let fractalFloat3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_float",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "float"),
        ],
        returnType: "float",
        code: perlinHelpers + """
            float {name}(float3 p, int octaves, float lacunarity, float diminish, float amplitude) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    nonisolated(unsafe) static let fractalVec3_2D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec3_2d",
        inputs: [
            ("p", "vec2"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec3"),
        ],
        returnType: "vec3",
        code: perlinHelpers + """
            float3 {name}(float2 p, int octaves, float lacunarity, float diminish, float3 amplitude) {
                float3 result = float3(0.0f);
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p3_2(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    nonisolated(unsafe) static let fractalVec3_3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec3",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec3"),
        ],
        returnType: "vec3",
        code: perlinHelpers + """
            float3 {name}(float3 p, int octaves, float lacunarity, float diminish, float3 amplitude) {
                float3 result = float3(0.0f);
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p3_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result * amplitude;
            }
            """,
    )

    nonisolated(unsafe) static let fractalVec2_3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec2",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec2"),
        ],
        returnType: "vec2",
        code: perlinHelpers + """
            float {name}_f3(float3 p, int octaves, float lacunarity, float diminish) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result;
            }
            float2 {name}(float3 p, int octaves, float lacunarity, float diminish, float2 amplitude) {
                float a = {name}_f3(p, octaves, lacunarity, diminish);
                float b = {name}_f3(p + float3(19.0f, 193.0f, 17.0f), octaves, lacunarity, diminish);
                return float2(a, b) * amplitude;
            }
            """,
    )

    nonisolated(unsafe) static let fractalVec4_3D: FunctionNode = FunctionNode.native(
        "mx_fractal_noise_vec4",
        inputs: [
            ("p", "vec3"), ("octaves", "int"), ("lacunarity", "float"),
            ("diminish", "float"), ("amplitude", "vec4"),
        ],
        returnType: "vec4",
        code: perlinHelpers + """
            float3 {name}_f3v(float3 p, int octaves, float lacunarity, float diminish) {
                float3 result = float3(0.0f);
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p3_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result;
            }
            float {name}_f3s(float3 p, int octaves, float lacunarity, float diminish) {
                float result = 0.0f;
                float amp = 1.0f;
                for (int i = 0; i < octaves; i++) {
                    result += amp * {name}_p1_3(p);
                    amp *= diminish;
                    p *= lacunarity;
                }
                return result;
            }
            float4 {name}(float3 p, int octaves, float lacunarity, float diminish, float4 amplitude) {
                float3 c = {name}_f3v(p, octaves, lacunarity, diminish);
                float f = {name}_f3s(p + float3(19.0f, 193.0f, 17.0f), octaves, lacunarity, diminish);
                return float4(c, f) * amplitude;
            }
            """,
    )

    private static let cellCode: String =
        hashCode + """
            float {name}_cellfloat1(float p) {
                int ix = int(floor(p));
                return {name}_bits01({name}_hash1(ix));
            }
            float {name}_cellfloat2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return {name}_bits01({name}_hash2(ix, iy));
            }
            float {name}_cellfloat3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                return {name}_bits01({name}_hash3(ix, iy, iz));
            }
            float3 {name}_cellvec1(float p) {
                int ix = int(floor(p));
                return float3(
                    {name}_bits01({name}_hash2(ix, 0)),
                    {name}_bits01({name}_hash2(ix, 1)),
                    {name}_bits01({name}_hash2(ix, 2))
                );
            }
            float3 {name}_cellvec2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return float3(
                    {name}_bits01({name}_hash3(ix, iy, 0)),
                    {name}_bits01({name}_hash3(ix, iy, 1)),
                    {name}_bits01({name}_hash3(ix, iy, 2))
                );
            }
            float3 {name}_cellvec3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                uint seed = 0xdeadbeefu + (4u << 2) + 13u;
                uint a = seed + uint(ix);
                uint b = seed + uint(iy);
                uint c = seed + uint(iz);
                uint3 mixed = {name}_bjmix(a, b, c);
                uint h0 = {name}_bjfinal(mixed.x, mixed.y, mixed.z);
                uint h1 = {name}_bjfinal(mixed.x + 1u, mixed.y, mixed.z);
                uint h2 = {name}_bjfinal(mixed.x + 2u, mixed.y, mixed.z);
                return float3(
                    {name}_bits01(h0),
                    {name}_bits01(h1),
                    {name}_bits01(h2)
                );
            }
            """

    nonisolated(unsafe) static let cellFloat2D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_float",
        inputs: [("p", "vec2")],
        returnType: "float",
        code: cellCode + "\nfloat {name}(float2 p) { return {name}_cellfloat2(p); }",
    )

    nonisolated(unsafe) static let cellFloat3D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_float",
        inputs: [("p", "vec3")],
        returnType: "float",
        code: cellCode + "\nfloat {name}(float3 p) { return {name}_cellfloat3(p); }",
    )

    nonisolated(unsafe) static let cellVec3_2D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_vec3",
        inputs: [("p", "vec2")],
        returnType: "vec3",
        code: cellCode + "\nfloat3 {name}(float2 p) { return {name}_cellvec2(p); }",
    )

    nonisolated(unsafe) static let cellVec3_3D: FunctionNode = FunctionNode.native(
        "mx_cell_noise_vec3",
        inputs: [("p", "vec3")],
        returnType: "vec3",
        code: cellCode + "\nfloat3 {name}(float3 p) { return {name}_cellvec3(p); }",
    )

    private static let worleyCode: String =
        hashCode + """
            float {name}_cellfloat2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return {name}_bits01({name}_hash2(ix, iy));
            }
            float {name}_cellfloat3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                return {name}_bits01({name}_hash3(ix, iy, iz));
            }
            float3 {name}_cellvec2(float2 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                return float3(
                    {name}_bits01({name}_hash3(ix, iy, 0)),
                    {name}_bits01({name}_hash3(ix, iy, 1)),
                    {name}_bits01({name}_hash3(ix, iy, 2))
                );
            }
            float3 {name}_cellvec3(float3 p) {
                int ix = int(floor(p.x));
                int iy = int(floor(p.y));
                int iz = int(floor(p.z));
                uint seed = 0xdeadbeefu + (4u << 2) + 13u;
                uint a = seed + uint(ix);
                uint b = seed + uint(iy);
                uint c = seed + uint(iz);
                uint3 mixed = {name}_bjmix(a, b, c);
                uint h0 = {name}_bjfinal(mixed.x, mixed.y, mixed.z);
                uint h1 = {name}_bjfinal(mixed.x + 1u, mixed.y, mixed.z);
                uint h2 = {name}_bjfinal(mixed.x + 2u, mixed.y, mixed.z);
                return float3({name}_bits01(h0), {name}_bits01(h1), {name}_bits01(h2));
            }
            float {name}_metric2(float2 diff, int metric) {
                if (metric == 2) { return abs(diff.x) + abs(diff.y); }
                if (metric == 3) { return max(abs(diff.x), abs(diff.y)); }
                return dot(diff, diff);
            }
            float {name}_metric3(float3 diff, int metric) {
                if (metric == 2) { return abs(diff.x) + abs(diff.y) + abs(diff.z); }
                if (metric == 3) { return max(abs(diff.x), max(abs(diff.y), abs(diff.z))); }
                return dot(diff, diff);
            }
            """

    nonisolated(unsafe) static let worleyFloat2D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_float_2d",
        inputs: [("texcoord", "vec2"), ("jitter", "float"), ("style", "int")],
        returnType: "float",
        code: worleyCode + """
            float {name}(float2 texcoord, float jitter, int style) {
                float2 floorPos = floor(texcoord);
                float2 localpos = texcoord - floorPos;
                float sqdist = 1e6f;
                float2 minpos = float2(0.0f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        float2 cell = float2(float(x), float(y));
                        float2 seed = cell + floorPos;
                        float2 off = float2(
                            {name}_cellfloat3(float3(seed.x, seed.y, 0.0f)),
                            {name}_cellfloat3(float3(seed.x, seed.y, 1.0f))
                        );
                        off = (off - 0.5f) * jitter + 0.5f;
                        float2 cellpos = cell + off - localpos;
                        float dist = dot(cellpos, cellpos);
                        if (dist < sqdist) {
                            sqdist = dist;
                            minpos = cellpos;
                        }
                    }
                }
                if (style == 1) {
                    sqdist = {name}_cellfloat2(minpos + texcoord);
                } else {
                    sqdist = sqrt(sqdist);
                }
                return sqdist;
            }
            """,
    )

    nonisolated(unsafe) static let worleyFloat3D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_float_3d",
        inputs: [("position", "vec3"), ("jitter", "float"), ("style", "int")],
        returnType: "float",
        code: worleyCode + """
            float {name}(float3 position, float jitter, int style) {
                int X = int(floor(position.x));
                int Y = int(floor(position.y));
                int Z = int(floor(position.z));
                float3 localpos = float3(
                    position.x - float(X),
                    position.y - float(Y),
                    position.z - float(Z)
                );
                float sqdist = 1e6f;
                float3 minpos = float3(0.0f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        for (int z = -1; z <= 1; z++) {
                            float3 off = {name}_cellvec3(float3(float(X + x), float(Y + y), float(Z + z)));
                            off = (off - 0.5f) * jitter + 0.5f;
                            float3 cellpos = float3(float(x), float(y), float(z)) + off - localpos;
                            float dist = dot(cellpos, cellpos);
                            if (dist < sqdist) {
                                sqdist = dist;
                                minpos = cellpos;
                            }
                        }
                    }
                }
                if (style == 1) {
                    sqdist = {name}_cellfloat3(minpos + position);
                } else {
                    sqdist = sqrt(sqdist);
                }
                return sqdist;
            }
            """,
    )

    nonisolated(unsafe) static let worleyVec3Style2D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_vec3_style_2d",
        inputs: [
            ("p", "vec2"), ("jitter", "float"), ("style", "int"), ("metric", "int"),
        ],
        returnType: "vec3",
        code: worleyCode + """
            float3 {name}(float2 p, float jitter, int style, int metric) {
                int X = int(floor(p.x));
                int Y = int(floor(p.y));
                float2 localpos = float2(p.x - float(X), p.y - float(Y));
                float sqdist = 1e6f;
                float2 minpos = float2(0.0f);
                float3 distances = float3(1e6f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        float2 cell = float2(float(x), float(y));
                        float3 tmp = {name}_cellvec2(float2(cell.x + float(X), cell.y + float(Y)));
                        float2 off = float2(tmp.x, tmp.y);
                        off = (off - 0.5f) * jitter + 0.5f;
                        float2 cellpos = cell + off - localpos;
                        float dist = {name}_metric2(cellpos, metric);
                        if (dist < sqdist) {
                            sqdist = dist;
                            minpos = cellpos;
                        }
                        if (dist < distances.x) {
                            distances.z = distances.y;
                            distances.y = distances.x;
                            distances.x = dist;
                        } else if (dist < distances.y) {
                            distances.z = distances.y;
                            distances.y = dist;
                        } else if (dist < distances.z) {
                            distances.z = dist;
                        }
                    }
                }
                float3 result = distances;
                if (metric == 0) { result = sqrt(result); }
                if (style == 1) { result = {name}_cellvec2(minpos + p); }
                return result;
            }
            """,
    )

    nonisolated(unsafe) static let worleyVec3Style3D: FunctionNode = FunctionNode.native(
        "mx_worley_noise_vec3_style_3d",
        inputs: [
            ("p", "vec3"), ("jitter", "float"), ("style", "int"), ("metric", "int"),
        ],
        returnType: "vec3",
        code: worleyCode + """
            float3 {name}(float3 p, float jitter, int style, int metric) {
                int X = int(floor(p.x));
                int Y = int(floor(p.y));
                int Z = int(floor(p.z));
                float3 localpos = float3(
                    p.x - float(X),
                    p.y - float(Y),
                    p.z - float(Z)
                );
                float sqdist = 1e6f;
                float3 minpos = float3(0.0f);
                float3 distances = float3(1e6f);
                for (int x = -1; x <= 1; x++) {
                    for (int y = -1; y <= 1; y++) {
                        for (int z = -1; z <= 1; z++) {
                            float3 cell = float3(float(x), float(y), float(z));
                            float3 off = {name}_cellvec3(float3(cell.x + float(X), cell.y + float(Y), cell.z + float(Z)));
                            off = (off - 0.5f) * jitter + 0.5f;
                            float3 cellpos = cell + off - localpos;
                            float dist = {name}_metric3(cellpos, metric);
                            if (dist < sqdist) {
                                sqdist = dist;
                                minpos = cellpos;
                            }
                            if (dist < distances.x) {
                                distances.z = distances.y;
                                distances.y = distances.x;
                                distances.x = dist;
                            } else if (dist < distances.y) {
                                distances.z = distances.y;
                                distances.y = dist;
                            } else if (dist < distances.z) {
                                distances.z = dist;
                            }
                        }
                    }
                }
                float3 result = distances;
                if (metric == 0) { result = sqrt(result); }
                if (style == 1) { result = {name}_cellvec3(minpos + p); }
                return result;
            }
            """,
    )
}

// MARK: - Library definition

/// The MaterialX standard node library.
///
/// The library maps MaterialX node categories to conversion closures and their
/// ordered input parameter names.
///
/// ```js
/// const entry = MtlXLibrary.hsvadjust;
/// const node = entry.nodeFunc( inNode, amount, nodeX );
/// ```
///
/// ```swift
/// let entry = MaterialXNodeLibrary.MtlXLibrary["hsvadjust"]
/// let node = entry?.nodeFunc([inNode, amount], nodeX)
/// ```
public enum MaterialXNodeLibrary: Sendable {
    /// All node library entries in declaration order.
    ///
    /// ```js
    /// for ( const entry of MXElements ) { }
    /// ```
    ///
    /// ```swift
    /// for entry in MaterialXNodeLibrary.elements { }
    /// ```
    public static let elements: [MaterialXLibraryNode] = {
        var result: [MaterialXLibraryNode] = []
        result += [
            ("add").mxLibraryNode(["in1", "in2"]) { args, _ in (args).mxArg(0).add((args).mxArg(1)) },
            ("subtract").mxLibraryNode(["in1", "in2"]) { args, _ in (args).mxArg(0).sub((args).mxArg(1)) },
            ("multiply").mxLibraryNode(["in1", "in2"]) { args, _ in (args).mxArg(0).mul((args).mxArg(1)) },
            ("divide").mxLibraryNode(["in1", "in2"]) { args, _ in (args).mxArg(0).div((args).mxArg(1)) },
            ("modulo").mxLibraryNode(["in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxModulo((args).mxArg(1, ConstNode(float: 1)))
            },
            ("absval").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).abs() },
            ("sign").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).sign() },
            ("floor").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).floor() },
            ("ceil").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).ceil() },
            ("round").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).round() },
            ("power").mxLibraryNode(["in1", "in2"]) { args, _ in
                (args).mxArg(0).pow((args).mxArg(1, ConstNode(float: 1)))
            },
            ("sin").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).sin() },
            ("cos").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).cos() },
            ("tan").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).tan() },
            ("asin").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).asin() },
            ("acos").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).acos() },
            ("atan2").mxLibraryNode(["iny", "inx"]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 0))).mxAtan2((args).mxArg(1, ConstNode(float: 1)))
            },
            ("sqrt").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).sqrt() },
            ("ln").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).log() },
            ("exp").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).exp() },
            ("fract").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).fract() },
            ("clamp").mxLibraryNode(["in", "low", "high"]) { args, _ in
                (args).mxArg(0).clamp((args).mxArg(1), (args).mxArg(2))
            },
            ("min").mxLibraryNode(["in1", "in2"]) { args, _ in (args).mxArg(0).min((args).mxArg(1)) },
            ("max").mxLibraryNode(["in1", "in2"]) { args, _ in (args).mxArg(0).max((args).mxArg(1)) },
            ("normalize").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).normalize() },
            ("magnitude").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).length() },
        ]
        result += [
            ("dot").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0) },
            ("dotproduct").mxLibraryNode(["in1", "in2"]) { args, _ in
                (args).mxArg(0).dot((args).mxArg(1))
            },
            ("viewdirection").mxLibraryNode(["space"]) { args, _ in
                ((args).mxStringArg(0, fallback: "world")).mxViewDirection()
            },
            ("crossproduct").mxLibraryNode(["in1", "in2"]) { args, _ in
                (args).mxArg(0).cross((args).mxArg(1))
            },
            ("distance").mxLibraryNode(["in1", "in2"]) { args, _ in
                (args).mxArg(0).distance((args).mxArg(1))
            },
            ("invert").mxLibraryNode(["in", "amount"]) { args, _ in
                ((args).mxArg(0)).mxInvert((args).mxArg(1, ConstNode(float: 1)))
            },
            ("transformmatrix").mxLibraryNode(["in", "mat"]) { args, _ in
                (args).mxArg(0).mul((args).mxArg(1))
            },
            ("transformnormal").mxLibraryNode(["in", "fromspace", "tospace"]) { args, _ in
                ((args).mxArg(0, Vector3Node(0, 0, 1))).mxTransformNormal(
                    (args).mxStringArg(1, fallback: "world"),
                    (args).mxStringArg(2, fallback: "world"),
                )
            },
            ("transformpoint").mxLibraryNode(["in", "fromspace", "tospace"]) { args, _ in
                ((args).mxArg(0, Vector3Node(0, 0, 0))).mxTransformPoint(
                    (args).mxStringArg(1, fallback: "world"),
                    (args).mxStringArg(2, fallback: "world"),
                )
            },
            ("transformvector").mxLibraryNode(["in", "fromspace", "tospace"]) { args, _ in
                ((args).mxArg(0, Vector3Node(0, 0, 0))).mxTransformVector(
                    (args).mxStringArg(1, fallback: "world"),
                    (args).mxStringArg(2, fallback: "world"),
                )
            },
            ("normalmap").mxLibraryNode(["in", "scale", "normal", "tangent", "bitangent"]) { args, _ in
                ((args).mxArg(0, Vector3Node(0.5, 0.5, 1.0))).mxNormalMap(
                    (args).mxArg(1, ConstNode(float: 1.0)),
                    (args).mxArg(2, Vector3Node(0, 0, 1)),
                    (args).mxArg(3, Vector3Node(1, 0, 0)),
                    (args).mxArg(4, Vector3Node(0, 1, 0)),
                )
            },
            ("transpose").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).transpose() },
            ("determinant").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).determinant() },
            ("invertmatrix").mxLibraryNode(["in"]) { args, _ in (args).mxArg(0).inverse() },
            ("creatematrix").mxLibraryNode(["in1", "in2", "in3"]) { args, _ in
                MXMatrix3ColumnsNode([(args).mxArg(0), (args).mxArg(1), (args).mxArg(2)])
            },
            ("remap").mxLibraryNode(["in", "inlow", "inhigh", "outlow", "outhigh"]) { args, _ in
                let input: Node = (args).mxArg(0)
                let inLow: Node = (args).mxArg(1)
                let inHigh: Node = (args).mxArg(2, ConstNode(float: 1 as Float))
                let outLow: Node = (args).mxArg(3, ConstNode(float: 0 as Float))
                let outHigh: Node = (args).mxArg(4, ConstNode(float: 1 as Float))
                let t: Node = input.sub(inLow).div(inHigh.sub(inLow))
                let span: Node = outHigh.sub(outLow)
                let scaled: Node = t.mul(span)
                return scaled.add(outLow)
            },
            ("range").mxLibraryNode(["in", "inlow", "inhigh", "outlow", "outhigh", "gamma"]) { args, _ in
                ((args).mxArg(0)).mxRange(
                    (args).mxArg(1),
                    (args).mxArg(2, ConstNode(float: 1)),
                    (args).mxArg(3, ConstNode(float: 0)),
                    (args).mxArg(4, ConstNode(float: 1)),
                    (args).mxArg(5, ConstNode(float: 1)),
                )
            },
            ("open_pbr_anisotropy").mxLibraryNode(["roughness", "anisotropy"]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 0))).mxOpenPBRAnisotropy((args).mxArg(1, ConstNode(float: 0)))
            },
            ("smoothstep").mxLibraryNode(["in", "low", "high"]) { args, _ in
                ((args).mxArg(0)).mxSmoothStep(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, ConstNode(float: 1)),
                )
            },
            ("luminance").mxLibraryNode(["in", "lumacoeffs"]) { args, _ in
                let input = (args).mxArg(0)
                let coefficients = (args).mxArg(1, MaterialXNodeLibraryPrivateSupport.mxWorkingLuminanceCoefficients())
                return input.dot(coefficients)
            },
            ("rgbtohsv").mxLibraryNode(["in"]) { args, _ in ((args).mxArg(0)).mxRGBToHSV() },
            ("hsvadjust").mxLibraryNode(["in", "amount"], usesNode: true) { args, nodeX in
                ((args).mxArg(0)).mxHSVAdjust((args).mxArg(1, Vector3Node(0, 1, 1)), nodeX)
            },
            ("facingratio").mxLibraryNode(["viewdirection", "normal", "faceforward", "invert"]) { args, _ in
                ((args).mxArg(0, PositionNode(.world))).mxFacingRatio(
                    (args).mxArg(1, NormalNode(.world)),
                    (args).mxArg(2, ConstNode(bool: true)),
                    (args).mxArg(3, ConstNode(bool: false)),
                )
            },
            ("hsvtorgb").mxLibraryNode(["in"]) { args, _ in ((args).mxArg(0)).mxHSVToRGB() },
            ("mix").mxLibraryNode(["bg", "fg", "mix"]) { args, _ in
                (args).mxArg(0).mix((args).mxArg(1), (args).mxArg(2))
            },
            ("minus").mxLibraryNode(["fg", "bg", "mix"]) { args, _ in
                ((args).mxArg(0)).mxMinus((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
            ("difference").mxLibraryNode(["fg", "bg", "mix"]) { args, _ in
                ((args).mxArg(0)).mxDifference((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
        ]
        result += [
            ("screen").mxLibraryNode(["fg", "bg", "mix"]) { args, _ in
                ((args).mxArg(0)).mxScreen((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
            ("overlay").mxLibraryNode(["fg", "bg", "mix"]) { args, _ in
                ((args).mxArg(0)).mxOverlay((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
            ("burn").mxLibraryNode(["fg", "bg", "mix"]) { args, _ in
                ((args).mxArg(0)).mxBurn((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
            ("dodge").mxLibraryNode(["fg", "bg", "mix"]) { args, _ in
                ((args).mxArg(0)).mxDodge((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
            ("colorcorrect").mxLibraryNode([
                "in", "hue", "saturation", "gamma", "lift", "gain", "contrast", "contrastpivot", "exposure",
            ]) { args, _ in
                ((args).mxArg(0)).mxColorCorrect(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, ConstNode(float: 1)),
                    (args).mxArg(3, ConstNode(float: 1)),
                    (args).mxArg(4, ConstNode(float: 0)),
                    (args).mxArg(5, ConstNode(float: 1)),
                    (args).mxArg(6, ConstNode(float: 1)),
                    (args).mxArg(7, ConstNode(float: 0.5)),
                    (args).mxArg(8, ConstNode(float: 0)),
                )
            },
            ("unpremult").mxLibraryNode(["in"]) { args, _ in ((args).mxArg(0)).mxUnpremult() },
            ("combine2").mxLibraryNode(["in1", "in2"]) { args, _ in
                (args).mxArg(0).vec2((args).mxArg(1))
            },
            ("combine3").mxLibraryNode(["in1", "in2", "in3"]) { args, _ in
                (args).mxArg(0).vec3((args).mxArg(1), (args).mxArg(2))
            },
            ("combine4").mxLibraryNode(["in1", "in2", "in3", "in4"]) { args, _ in
                (args).mxArg(0).vec4((args).mxArg(1), (args).mxArg(2), (args).mxArg(3))
            },
            ("ramplr").mxLibraryNode(["valuel", "valuer", "texcoord"]) { args, _ in
                ((args).mxArg(0)).mxRampLR((args).mxArg(1), (args).mxArg(2, UVNode()))
            },
            ("ramptb").mxLibraryNode(["valueb", "valuet", "texcoord"]) { args, _ in
                ((args).mxArg(0)).mxRampTB((args).mxArg(1), (args).mxArg(2, UVNode()))
            },
            ("ramp4").mxLibraryNode(["valuetl", "valuetr", "valuebl", "valuebr", "texcoord"]) { args, _ in
                ((args).mxArg(0)).mxRamp4(
                    (args).mxArg(1),
                    (args).mxArg(2),
                    (args).mxArg(3),
                    (args).mxArg(4, UVNode()),
                )
            },
            ("ramp_gradient").mxLibraryNode([
                "x", "interval1", "interval2", "color1", "color2", "interpolation", "prev_color", "interval_num",
                "num_intervals",
            ]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 0))).mxRampGradient(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, ConstNode(float: 1)),
                    (args).mxArg(3, Vector4Node(0, 0, 0, 1)),
                    (args).mxArg(4, Vector4Node(1, 1, 1, 1)),
                    (args).mxArg(5, ConstNode(float: 1)),
                    (args).mxArg(6, Vector4Node(0, 0, 0, 1)),
                    (args).mxArg(7, ConstNode(float: 1)),
                    (args).mxArg(8, ConstNode(float: 2)),
                )
            },
            ("ramp").mxLibraryNode([
                "texcoord", "type", "interpolation", "num_intervals",
                "interval1", "color1", "interval2", "color2",
                "interval3", "color3", "interval4", "color4",
                "interval5", "color5", "interval6", "color6",
                "interval7", "color7", "interval8", "color8",
                "interval9", "color9", "interval10", "color10",
            ]) { args, _ in
                let rest = args.count > 4 ? Array(args.dropFirst(4)) : []
                return ((args).mxArg(0, Vector2Node(0, 0))).mxRamp(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, ConstNode(float: 1)),
                    (args).mxArg(3, ConstNode(float: 2)),
                    rest,
                )
            },
            ("splitlr").mxLibraryNode(["valuel", "valuer", "center", "texcoord"]) { args, _ in
                ((args).mxArg(0)).mxSplitLR(
                    (args).mxArg(1),
                    (args).mxArg(2, ConstNode(float: 0.5)),
                    (args).mxArg(3, UVNode()),
                )
            },
            ("splittb").mxLibraryNode(["valueb", "valuet", "center", "texcoord"]) { args, _ in
                ((args).mxArg(0)).mxSplitTB(
                    (args).mxArg(1),
                    (args).mxArg(2, ConstNode(float: 0.5)),
                    (args).mxArg(3, UVNode()),
                )
            },
            ("noise2d").mxLibraryNode(["texcoord", "amplitude", "pivot"], usesNode: true) { args, nodeX in
                ((args).mxArg(0, UVNode())).mxNoiseMaterialX(
                    (args).mxArg(1, ConstNode(float: 1)),
                    (args).mxArg(2, ConstNode(float: 0)),
                    nodeX,
                )
            },
            ("noise3d").mxLibraryNode(["position", "amplitude", "pivot"], usesNode: true) { args, nodeX in
                ((args).mxArg(0, PositionNode(.local))).mxNoiseMaterialX(
                    (args).mxArg(1, ConstNode(float: 1)),
                    (args).mxArg(2, ConstNode(float: 0)),
                    nodeX,
                )
            },
            ("fractal2d").mxLibraryNode(
                ["texcoord", "octaves", "lacunarity", "diminish", "amplitude"],
                usesNode: true,
            ) {
                args,
                nodeX in
                ((args).mxArg(0, UVNode())).mxFractalNoiseMaterialX2D(
                    (args).mxArg(1, ConstNode(float: 3)),
                    (args).mxArg(2, ConstNode(float: 2)),
                    (args).mxArg(3, ConstNode(float: 0.5)),
                    (args).mxArg(4, ConstNode(float: 1)),
                    nodeX,
                )
            },
            ("fractal3d").mxLibraryNode(
                ["position", "octaves", "lacunarity", "diminish", "amplitude"],
                usesNode: true,
            ) {
                args,
                nodeX in
                ((args).mxArg(0, PositionNode(.local))).mxFractalNoiseMaterialX3D(
                    (args).mxArg(1, ConstNode(float: 3)),
                    (args).mxArg(2, ConstNode(float: 2)),
                    (args).mxArg(3, ConstNode(float: 0.5)),
                    (args).mxArg(4, ConstNode(float: 1)),
                    nodeX,
                )
            },
            ("cellnoise2d").mxLibraryNode(["texcoord"], usesNode: true) { args, nodeX in
                ((args).mxArg(0, UVNode())).mxCellNoiseMaterialX(nodeX)
            },
            ("cellnoise3d").mxLibraryNode(["position"], usesNode: true) { args, nodeX in
                ((args).mxArg(0, PositionNode(.local))).mxCellNoiseMaterialX(nodeX)
            },
            ("randomfloat").mxLibraryNode(["in", "min", "max", "seed"], usesNode: true) { args, nodeX in
                ((args).mxArg(0)).mxRandomFloatMaterialX(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, ConstNode(float: 1)),
                    (args).mxArg(3),
                    nodeX,
                )
            },
            ("randomcolor").mxLibraryNode([
                "in", "huelow", "huehigh", "saturationlow", "saturationhigh", "brightnesslow", "brightnesshigh",
                "seed",
            ]) { args, _ in
                ((args).mxArg(0)).mxRandomColor(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, ConstNode(float: 1)),
                    (args).mxArg(3, ConstNode(float: 0.825)),
                    (args).mxArg(4, ConstNode(float: 1)),
                    (args).mxArg(5, ConstNode(float: 1)),
                    (args).mxArg(6, ConstNode(float: 1)),
                    (args).mxArg(7),
                )
            },
            ("worleynoise2d").mxLibraryNode(["texcoord", "jitter", "style"], usesNode: true) { args, nodeX in
                ((args).mxArg(0, UVNode())).mxWorleyNoiseMaterialX(
                    (args).mxArg(1, ConstNode(float: 1)),
                    (args).mxArg(2, ConstNode(float: 0)),
                    nodeX,
                    is3D: false,
                )
            },
            ("worleynoise3d").mxLibraryNode(["position", "jitter", "style"], usesNode: true) { args, nodeX in
                ((args).mxArg(0, PositionNode(.local))).mxWorleyNoiseMaterialX(
                    (args).mxArg(1, ConstNode(float: 1)),
                    (args).mxArg(2, ConstNode(float: 0)),
                    nodeX,
                    is3D: true,
                )
            },
            ("unifiednoise2d").mxLibraryNode([
                "type", "texcoord", "freq", "offset", "jitter", "outmin", "outmax",
                "clampoutput", "octaves", "lacunarity", "diminish", "style",
            ]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 0))).mxUnifiedNoise2D(
                    (args).mxArg(1, UVNode()),
                    (args).mxArg(2, Vector2Node(1, 1)),
                    (args).mxArg(3, Vector2Node(0, 0)),
                    (args).mxArg(4, ConstNode(float: 1)),
                    (args).mxArg(5, ConstNode(float: 0)),
                    (args).mxArg(6, ConstNode(float: 1)),
                    (args).mxArg(7, ConstNode(bool: false)),
                    (args).mxArg(8, ConstNode(float: 1)),
                    (args).mxArg(9, ConstNode(float: 2)),
                    (args).mxArg(10, ConstNode(float: 0.5)),
                    (args).mxArg(11, ConstNode(float: 0)),
                )
            },
        ]
        result += [
            ("unifiednoise3d").mxLibraryNode([
                "type", "position", "freq", "offset", "jitter", "outmin", "outmax",
                "clampoutput", "octaves", "lacunarity", "diminish", "style",
            ]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 0))).mxUnifiedNoise3D(
                    (args).mxArg(1, PositionNode(.local)),
                    (args).mxArg(2, Vector3Node(1, 1, 1)),
                    (args).mxArg(3, Vector3Node(0, 0, 0)),
                    (args).mxArg(4, ConstNode(float: 1)),
                    (args).mxArg(5, ConstNode(float: 0)),
                    (args).mxArg(6, ConstNode(float: 1)),
                    (args).mxArg(7, ConstNode(bool: false)),
                    (args).mxArg(8, ConstNode(float: 1)),
                    (args).mxArg(9, ConstNode(float: 2)),
                    (args).mxArg(10, ConstNode(float: 0.5)),
                    (args).mxArg(11, ConstNode(float: 0)),
                )
            },
            ("place2d").mxLibraryNode(["texcoord", "pivot", "scale", "rotate", "offset", "operationorder"]) { args, _ in
                ((args).mxArg(0, Vector2Node(0, 0))).mxPlace2D(
                    (args).mxArg(1, Vector2Node(0, 0)),
                    (args).mxArg(2, Vector2Node(1, 1)),
                    (args).mxArg(3, ConstNode(float: 0)),
                    (args).mxArg(4, Vector2Node(0, 0)),
                    (args).mxArg(5, ConstNode(int: 0)),
                )
            },
            ("safepower").mxLibraryNode(["in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxSafepower((args).mxArg(1, ConstNode(float: 1)))
            },
            ("contrast").mxLibraryNode(["in", "amount", "pivot"]) { args, _ in
                ((args).mxArg(0)).mxContrast(
                    (args).mxArg(1, ConstNode(float: 1)),
                    (args).mxArg(2, ConstNode(float: 0.5)),
                )
            },
            ("saturate").mxLibraryNode(["in", "amount"]) { args, _ in
                ((args).mxArg(0)).mxSaturation((args).mxArg(1, ConstNode(float: 1)))
            },
            ("extract").mxLibraryNode(["in", "index"]) { args, _ in
                let input = (args).mxArg(0)
                let index = ((args.count > 1 ? args[1] : nil) as Node?).mxConstantInt() ?? 0
                return (input).mxElementNode(index)
            },
            ("separate2").mxLibraryNode(["in"]) { args, _ in ((args).mxArg(0)).mxElementNode(0) },
            ("separate3").mxLibraryNode(["in"]) { args, _ in ((args).mxArg(0)).mxElementNode(0) },
            ("separate4").mxLibraryNode(["in"]) { args, _ in ((args).mxArg(0)).mxElementNode(0) },
            ("reflect").mxLibraryNode(["in", "normal"]) { args, _ in
                (args).mxArg(0).reflect((args).mxArg(1))
            },
            ("refract").mxLibraryNode(["in", "normal", "ior"]) { args, _ in
                (args).mxArg(0).refract((args).mxArg(1), (args).mxArg(2, ConstNode(float: 1)))
            },
            ("time").mxLibraryNode([]) { _, _ in MXTimers.time() },
            ("frame").mxLibraryNode([]) { _, _ in MXTimers.frame() },
            ("ifgreater").mxLibraryNode(["value1", "value2", "in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxIfGreater((args).mxArg(1), (args).mxArg(2), (args).mxArg(3))
            },
            ("ifgreatereq").mxLibraryNode(["value1", "value2", "in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxIfGreaterEq((args).mxArg(1), (args).mxArg(2), (args).mxArg(3))
            },
            ("ifequal").mxLibraryNode(["value1", "value2", "in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxIfEqual((args).mxArg(1), (args).mxArg(2), (args).mxArg(3))
            },
            ("rotate2d").mxLibraryNode(["in", "amount"]) { args, _ in
                ((args).mxArg(0, Vector2Node(0, 0))).mxRotate2D((args).mxArg(1, ConstNode(float: 0)))
            },
            ("rotate3d").mxLibraryNode(["in", "amount", "axis"]) { args, _ in
                ((args).mxArg(0, Vector3Node(0, 0, 0))).mxRotate3D(
                    (args).mxArg(1, ConstNode(float: 0)),
                    (args).mxArg(2, Vector3Node(0, 1, 0)),
                )
            },
            ("heighttonormal").mxLibraryNode(["in", "scale", "texcoord"]) { args, _ in
                ((args).mxArg(0)).mxHeightToNormal((args).mxArg(1, ConstNode(float: 1)), (args).mxArg(2, UVNode()))
            },
            ("and").mxLibraryNode(["in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxToBoolean().and(((args).mxArg(1)).mxToBoolean())
            },
            ("or").mxLibraryNode(["in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxToBoolean().or(((args).mxArg(1)).mxToBoolean())
            },
            ("xor").mxLibraryNode(["in1", "in2"]) { args, _ in
                ((args).mxArg(0)).mxToBoolean().xor(((args).mxArg(1)).mxToBoolean())
            },
            ("not").mxLibraryNode(["in"]) { args, _ in
                ((args).mxArg(0)).mxToBoolean().not()
            },
            ("checkerboard").mxLibraryNode(["color1", "color2", "uvtiling", "uvoffset", "texcoord"]) { args, _ in
                ((args).mxArg(0, Vector3Node(1, 1, 1))).mxCheckerboard(
                    (args).mxArg(1, Vector3Node(0, 0, 0)),
                    (args).mxArg(2, Vector2Node(8, 8)),
                    (args).mxArg(3, Vector2Node(0, 0)),
                    (args).mxArg(4, UVNode()),
                )
            },
            ("circle").mxLibraryNode(["texcoord", "center", "radius"]) { args, _ in
                ((args).mxArg(0, UVNode())).mxCircle(
                    (args).mxArg(1, Vector2Node(0, 0)),
                    (args).mxArg(2, ConstNode(float: 0.5)),
                )
            },
            ("bump").mxLibraryNode(["height", "scale", "normal", "tangent", "bitangent"]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 0))).mxBump(
                    (args).mxArg(1, ConstNode(float: 1)),
                    (args).mxArg(2, NormalNode(.world)),
                    (args).mxArg(3, Vector3Node(1, 0, 0)),
                    (args).mxArg(4, Vector3Node(0, 1, 0)),
                )
            },
            ("blackbody").mxLibraryNode(["temperature"]) { args, _ in
                ((args).mxArg(0, ConstNode(float: 5000))).mxBlackbody()
            },
        ]
        return result
    }()

    /// The node library keyed by MaterialX node category.
    ///
    /// ```js
    /// const entry = MtlXLibrary.checkerboard;
    /// ```
    ///
    /// ```swift
    /// let entry = MaterialXNodeLibrary.MtlXLibrary["checkerboard"]
    /// ```
    public static let MtlXLibrary: [String: MaterialXLibraryNode] = {
        var library: [String: MaterialXLibraryNode] = [:]
        for entry in elements {
            library[entry.name] = entry
        }
        return library
    }()

    /// The node library keyed by MaterialX node category.
    ///
    /// ```js
    /// MtlXLibrary.circle;
    /// ```
    ///
    /// ```swift
    /// MaterialXNodeLibrary.mtlXLibrary["circle"]
    /// ```
    public static var mtlXLibrary: [String: MaterialXLibraryNode] { MtlXLibrary }

    /// Installs the standard library into a compile context.
    ///
    /// ```js
    /// compileContext.nodeLibrary = MtlXLibrary;
    /// ```
    ///
    /// ```swift
    /// MaterialXNodeLibrary.install(in: context)
    /// ```
    public static func install(in context: MaterialXCompileContext) {
        context.nodeLibrary = MtlXLibrary
    }

    /// Installs the standard library into a MaterialX document.
    ///
    /// ```js
    /// document.compileContext.nodeLibrary = MtlXLibrary;
    /// ```
    ///
    /// ```swift
    /// MaterialXNodeLibrary.install(in: document)
    /// ```
    public static func install(in document: MaterialXDocument) {
        install(in: document.compileContext)
    }

    /// Creates a compile context that uses the standard library.
    ///
    /// ```js
    /// const context = { nodeLibrary: MtlXLibrary };
    /// ```
    ///
    /// ```swift
    /// let context = MaterialXNodeLibrary.makeCompileContext(uvSpace: "top-left")
    /// ```
    public static func makeCompileContext(uvSpace: String = "bottom-left") -> MaterialXCompileContext {
        let context = MaterialXCompileContext(uvSpace: uvSpace)
        install(in: context)
        return context
    }
}

extension String {
    fileprivate func mxLibraryNode(
        _ params: [String],
        usesNode: Bool = false,
        _ nodeFunc: @escaping @Sendable ([Node], MaterialXNode?) -> Node,
    ) -> MaterialXLibraryNode {
        MaterialXLibraryNode(name: self, params: params, usesNode: usesNode, nodeFunc: nodeFunc)
    }
}

private enum MaterialXNodeLibraryPrivateSupport: Sendable {
    fileprivate static func mxFractalOffset2D() -> Node {
        Vector2Node(19, 193)
    }
    fileprivate static func mxRGBToHSVFunction() -> FunctionNode {
        FunctionNode.native(
            "mx_rgbtohsv",
            inputs: [("c", "vec3")],
            returnType: "vec3",
            code: """
                float3 {name}(float3 c) {
                    float r = c.x;
                    float g = c.y;
                    float b = c.z;
                    float mincomp = min(r, min(g, b));
                    float maxcomp = max(r, max(g, b));
                    float delta = maxcomp - mincomp;
                    float h = 0.0f;
                    float s = 0.0f;
                    float v = maxcomp;
                    if (maxcomp > 0.0f) { s = delta / maxcomp; } else { s = 0.0f; }
                    if (s <= 0.0f) {
                        h = 0.0f;
                    } else {
                        if (r >= maxcomp) { h = (g - b) / delta; }
                        else if (g >= maxcomp) { h = 2.0f + (b - r) / delta; }
                        else { h = 4.0f + (r - g) / delta; }
                        h *= (1.0f / 6.0f);
                        if (h < 0.0f) { h += 1.0f; }
                    }
                    return float3(h, s, v);
                }
                """,
        )
    }
    fileprivate static func mxHSVToRGBFunction() -> FunctionNode {
        FunctionNode.native(
            "mx_hsvtorgb",
            inputs: [("hsv", "vec3")],
            returnType: "vec3",
            code: """
                float3 {name}(float3 hsv) {
                    float s = hsv.y;
                    float v = hsv.z;
                    float3 result = float3(0.0f);
                    if (s < 0.0001f) {
                        result = float3(v, v, v);
                    } else {
                        float h = hsv.x;
                        h = fract(h) * 6.0f;
                        int hi = int(trunc(h));
                        float f = h - float(hi);
                        float p = v * (1.0f - s);
                        float q = v * (1.0f - s * f);
                        float t = v * (1.0f - s * (1.0f - f));
                        if (hi == 0) { result = float3(v, t, p); }
                        else if (hi == 1) { result = float3(q, v, p); }
                        else if (hi == 2) { result = float3(p, v, t); }
                        else if (hi == 3) { result = float3(p, q, v); }
                        else if (hi == 4) { result = float3(t, p, v); }
                        else { result = float3(v, p, q); }
                    }
                    return result;
                }
                """,
        )
    }
    fileprivate static func mxApplyBlendByChannel(
        _ channelFunc: (Node, Node, Node) -> Node,
        _ fg: Node,
        _ bg: Node,
        _ mixval: Node,
    ) -> Node {
        if ((fg) as Node?).mxIsVec4Like() || ((bg) as Node?).mxIsVec4Like() {
            return channelFunc((fg).mxElementNode(0), (bg).mxElementNode(0), mixval).vec4(
                channelFunc((fg).mxElementNode(1), (bg).mxElementNode(1), mixval),
                channelFunc((fg).mxElementNode(2), (bg).mxElementNode(2), mixval),
                channelFunc((fg).mxElementNode(3), (bg).mxElementNode(3), mixval),
            )
        }
        if ((fg) as Node?).mxIsVec3Like() || ((bg) as Node?).mxIsVec3Like() {
            return channelFunc((fg).mxElementNode(0), (bg).mxElementNode(0), mixval).vec3(
                channelFunc((fg).mxElementNode(1), (bg).mxElementNode(1), mixval),
                channelFunc((fg).mxElementNode(2), (bg).mxElementNode(2), mixval),
            )
        }
        return channelFunc(fg, bg, mixval)
    }
    fileprivate static func mxWorkingLuminanceCoefficients() -> Node {
        var coefficients = Vector3()
        ColorManagement.getLuminanceCoefficients(&coefficients)
        return Vector3Node(coefficients.x, coefficients.y, coefficients.z)
    }
    fileprivate static func mxConstantNumber(_ value: Any?) -> Float? {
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
