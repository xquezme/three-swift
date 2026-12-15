import CoreGraphics
import Foundation
extension TextureNode {
    /// Separates and offsets red, green, and blue channels for an RGB shift effect.
    public func rgbShift(_ amount: Node? = nil, _ angle: Node? = nil) -> Node {
        let uvNode = self.uvNode
        let amountNode = amount ?? ConstNode(float: 0.005)
        let angleNode = angle ?? ConstNode(float: 0)
        let offset = angleNode.cos().vec2(angleNode.sin()).mul(amountNode)
        let cr = TextureNode(self.texture, uvNode: uvNode.add(offset))
        let cga = TextureNode(self.texture, uvNode: uvNode)
        let cb = TextureNode(self.texture, uvNode: uvNode.sub(offset))
        return cr.x.vec4(cga.y, cb.z, cga.w)
    }
}
extension Node {
    /// Applies a dot-screen halftone pattern to a color node.
    public func dotScreen(
        angle: Node? = nil,
        scale: Node? = nil,
        screenSize: Node? = nil,
    ) -> Node {
        let angleNode = angle ?? ConstNode(float: 1.57)
        let scaleNode = scale ?? ConstNode(float: 1)
        let screen = screenSize ?? Vector2Node(1, 1)
        let s = angleNode.sin()
        let c = angleNode.cos()
        let tex = UVNode().mul(screen)
        let point = c.mul(tex.x).sub(s.mul(tex.y)).vec2(s.mul(tex.x).add(c.mul(tex.y))).mul(scaleNode)
        let pattern = point.x.sin().mul(point.y.sin()).mul(4)
        let average = self.x.add(self.y).add(self.z).div(3)
        return average.mul(10).sub(5).add(pattern).vec3().vec4(self.w)
    }
}
extension TextureNode {
    /// Applies chromatic aberration by sampling red, green, and blue channels at scaled UVs.
    public func chromaticAberration(
        strength: Node? = nil,
        center: Node? = nil,
        scale: Node? = nil,
    ) -> Node {
        let uvNode = self.uvNode
        let strengthNode = strength ?? ConstNode(float: 1)
        let centerNode = center ?? Vector2Node(0.5, 0.5)
        let scaleNode = scale ?? ConstNode(float: 1.1)
        let offset = uvNode.sub(centerNode)
        let distance = offset.length()
        let redScale = ConstNode(float: 1).add(scaleNode.mul(0.02).mul(strengthNode))
        let blueScale = ConstNode(float: 1).sub(scaleNode.mul(0.02).mul(strengthNode))
        let aberration = strengthNode.mul(distance)
        let redUV = centerNode.add(offset.mul(redScale)).add(offset.mul(aberration).mul(0.01))
        let greenUV = centerNode.add(offset)
        let blueUV = centerNode.add(offset.mul(blueScale)).add(offset.mul(aberration).mul(-0.01))
        let r = TextureNode(self.texture, uvNode: redUV).x
        let g = TextureNode(self.texture, uvNode: greenUV).y
        let b = TextureNode(self.texture, uvNode: blueUV).z
        let a = TextureNode(self.texture, uvNode: uvNode).w
        return r.vec4(g, b, a)
    }
}
extension TextureNode {
    /// Applies Sobel edge detection to a texture node and returns gradient magnitude.
    public func sobel() -> Node {
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let coefficients: [(Int, Int, Float, Float)] = [
            (-1, -1, -1, -1), (0, -1, -2, 0), (1, -1, 1, 1),
            (-1, 0, 0, -2), (0, 0, 0, 0), (1, 0, 2, 0),
            (-1, 1, 1, -1), (0, 1, 2, 0), (1, 1, 1, 1),
        ]
        var gx: Node?
        var gy: Node?
        let luminanceWeights = Vector3Node(0.2126, 0.7152, 0.0722)
        for (x, y, cx, cy) in coefficients {
            let sample = TextureNode(
                self.texture,
                uvNode: uvNode.add(texel.mul(ConstNode(float: Float(x)).vec2(ConstNode(float: Float(y))))),
            )
            let lum = sample.xyz.dot(luminanceWeights)
            let gxTerm = lum.mul(ConstNode(float: cx))
            let gyTerm = lum.mul(ConstNode(float: cy))
            gx = gx.map { $0.add(gxTerm) } ?? gxTerm
            gy = gy.map { $0.add(gyTerm) } ?? gyTerm
        }
        let x = gx ?? ConstNode(float: 0)
        let y = gy ?? ConstNode(float: 0)
        let magnitude = x.mul(x).add(y.mul(y)).sqrt()
        return magnitude.vec3().vec4(ConstNode(float: 1))
    }
}
extension TextureNode {
    /// Creates a transition between two texture nodes with an optional transition mask texture.
    public func transition(
        _ textureNodeB: TextureNode,
        _ mixTextureNode: TextureNode,
        _ mixRatio: Node,
        _ threshold: Node,
        _ useTexture: Node,
    ) -> Node {
        let texelOne = TextureNode(self.texture, uvNode: self.uvNode)
        let texelTwo = TextureNode(textureNodeB.texture, uvNode: textureNodeB.uvNode)
        let transitionTexel = TextureNode(mixTextureNode.texture, uvNode: mixTextureNode.uvNode)
        let safeThreshold = threshold.max(ConstNode(float: 1e-5))
        let r = mixRatio.mul(threshold.mul(2).add(1)).sub(threshold)
        let maskFactor = transitionTexel.x.sub(r).mul(ConstNode(float: 1).div(safeThreshold)).clamp(0, 1)
        let withTexture = texelOne.mix(texelTwo, maskFactor)
        let withoutTexture = texelTwo.mix(texelOne, mixRatio)
        return useTexture.greaterThan(0.5).select(withTexture, withoutTexture)
    }
}
extension TextureNode {
    /// Applies contrast-adaptive RCAS sharpening to a texture node.
    public func sharpen(
        sharpness: Node? = nil,
        denoise: Node? = nil,
    ) -> Node {
        let sharpnessNode = sharpness ?? ConstNode(float: 0.2)
        let denoiseNode = denoise ?? ConstNode(float: 0)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        func sample(_ offsetX: Float, _ offsetY: Float) -> Node {
            let offset = texel.mul(ConstNode(float: offsetX).vec2(offsetY))
            return TextureNode(self.texture, uvNode: uvNode.add(offset))
        }
        let e = sample(0, 0)
        let b = sample(0, -1)
        let d = sample(-1, 0)
        let f = sample(1, 0)
        let h = sample(0, 1)
        func luma(_ s: Node) -> Node {
            s.y.add(s.z.add(s.x).mul(0.5))
        }
        let bL = luma(b)
        let dL = luma(d)
        let eL = luma(e)
        let fL = luma(f)
        let hL = luma(h)
        let con = ConstNode(float: 2).pow(sharpnessNode.negate())
        let mn4 = b.xyz.min(d.xyz).min(f.xyz.min(h.xyz))
        let mx4 = b.xyz.max(d.xyz).max(f.xyz.max(h.xyz))
        let hitMin = mn4.min(e.xyz).div(mx4.mul(4))
        let hitMax = mx4.max(e.xyz).oneMinus().div(mn4.mul(4).sub(4))
        let lobeRGB = hitMin.negate().max(hitMax)
        let lobe = ConstNode(float: -0.1875).max(lobeRGB.x.max(lobeRGB.y.max(lobeRGB.z)).min(ConstNode(float: 0))).mul(
            con
        )
        let nz = bL.add(dL).add(fL).add(hL).mul(0.25).sub(eL)
        let nzRange = bL.max(dL).max(eL.max(fL.max(hL))).sub(bL.min(dL).min(eL.min(fL.min(hL))))
        let nzFactor = ConstNode(float: 1).sub(
            nz.abs().div(nzRange.max(ConstNode(float: 1.0 / 65536.0))).saturate().mul(0.5)
        )
        let effectiveLobe = denoiseNode.greaterThan(0.5).select(lobe.mul(nzFactor), lobe)
        let sum = b.xyz.add(d.xyz).add(f.xyz).add(h.xyz)
        let result = sum.mul(effectiveLobe).add(e.xyz).div(effectiveLobe.mul(4).add(1))
        return result.vec4(e.w)
    }
}
extension TextureNode {
    /// Applies horizontal CRT color bleeding to a texture node.
    public func colorBleeding(amount: Node? = nil) -> Node {
        let amountNode = amount ?? ConstNode(float: 0.002)
        let uvNode = self.uvNode
        func sample(_ offset: Node) -> Node {
            TextureNode(self.texture, uvNode: uvNode.sub(offset))
        }
        let original = TextureNode(self.texture, uvNode: uvNode)
        let left1 = sample(amountNode.vec2(ConstNode(float: 0)))
        let left2 = sample(amountNode.mul(2).vec2(ConstNode(float: 0)))
        let left3 = sample(amountNode.mul(3).vec2(ConstNode(float: 0)))
        let r = original.x.add(left1.x.mul(0.4)).add(left2.x.mul(0.2)).add(left3.x.mul(0.1))
        let g = original.y.add(left1.y.mul(0.25)).add(left2.y.mul(0.1))
        let b = original.z.add(left1.z.mul(0.15))
        return r.div(1.7).clamp(0, 1).vec3(g.div(1.35).clamp(0, 1), b.div(1.15).clamp(0, 1))
    }
}
extension Node {
    /// Applies animated CRT scanlines to a color node.
    public func scanlines(
        intensity: Node? = nil,
        count: Node? = nil,
        speed: Node? = nil,
        coord: Node? = nil,
        time: Node? = nil,
    ) -> Node {
        let intensityNode = intensity ?? ConstNode(float: 0.3)
        let countNode = count ?? ConstNode(float: 240)
        let speedNode = speed ?? ConstNode(float: 0)
        let coordNode = coord ?? UVNode()
        let timeNode = time ?? ConstNode(float: 0)
        let animatedY = coordNode.y.sub(timeNode.mul(speedNode))
        let scanline = animatedY.mul(countNode).sin()
        let scanlineIntensity = scanline.mul(0.5).add(0.5).mul(intensityNode)
        return self.mul(ConstNode(float: 1).sub(scanlineIntensity))
    }
}
extension Node {
    /// Applies a radial CRT vignette to a color node.
    public func vignette(
        intensity: Node? = nil,
        smoothness: Node? = nil,
        coord: Node? = nil,
    ) -> Node {
        let intensityNode = intensity ?? ConstNode(float: 0.4)
        let smoothnessNode = smoothness ?? ConstNode(float: 0.5)
        let coordNode = coord ?? UVNode()
        let mask = (coordNode).circle(ConstNode(float: 1.42), smoothnessNode)
        let vignetteAmount = ConstNode(float: 1).sub(intensityNode).mix(ConstNode(float: 1), mask)
        return self.mul(vignetteAmount)
    }
}
extension Node {
    /// Applies a procedural film grain effect to a color node.
    public func film(
        intensity: Node? = nil,
        uvNode: Node? = nil,
        time: Node? = nil,
    ) -> Node {
        let intensityNode = intensity
        let coord = uvNode ?? UVNode()
        let timeNode = time ?? ConstNode(float: 0)
        let seed = coord.add(timeNode).fract()
        let noise = seed.dot(Vector2Node(12.9898, 78.233)).sin().mul(43758.5453).fract()
        let base = self.xyz
        var color = base.add(base.mul(noise.add(0.1).clamp(0, 1)))
        if let intensityNode {
            color = base.mix(color, intensityNode)
        }
        return color.vec4(self.w)
    }
}
extension TextureNode {
    /// Applies a 16-tap bilateral denoise to a texture node using luminance, depth, and normal weights.
    public func denoise(
        depthNode: TextureNode,
        normalNode: TextureNode? = nil,
        lumaPhi: Node? = nil,
        depthPhi: Node? = nil,
        normalPhi: Node? = nil,
        radius: Int = 5,
    ) -> Node {
        let lumaPhiNode = lumaPhi ?? ConstNode(float: 5)
        let depthPhiNode = depthPhi ?? ConstNode(float: 5)
        let normalPhiNode = normalPhi ?? ConstNode(float: 5)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let lumWeights = Vector3Node(0.2126, 0.7152, 0.0722)
        let center = TextureNode(self.texture, uvNode: uvNode)
        let centerLuma = center.xyz.dot(lumWeights)
        let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
        let centerNormal: Node? = normalNode.map { TextureNode($0.texture, uvNode: uvNode).xyz }
        var totalWeight: Node = ConstNode(float: 1)
        var denoised: Node = center.xyz
        var seed: Float = 0.173
        for sample in 0..<16 {
            seed = (seed + 0.6180339887).truncatingRemainder(dividingBy: 1)
            let angle = Float(sample) * (2 * Float.pi / 16)
            let ring = Foundation.sqrt(seed)
            let offset = ConstNode(float: angle).cos().vec2(ConstNode(float: angle).sin())
                .mul(ConstNode(float: ring)).mul(ConstNode(float: Float(radius))).mul(texel)
            let sampleUV = uvNode.add(offset)
            let sampleColor = TextureNode(self.texture, uvNode: sampleUV)
            let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
            let lumaDiff = sampleColor.xyz.dot(lumWeights).sub(centerLuma).abs()
            let lumaSim = ConstNode(float: 1).sub(lumaDiff.div(lumaPhiNode)).max(ConstNode(float: 0))
            let depthDiff = sampleDepth.sub(centerDepth).abs()
            let depthSim = ConstNode(float: 1).sub(depthDiff.div(depthPhiNode)).max(ConstNode(float: 0))
            var weight: Node = lumaSim.mul(depthSim)
            if let centerNormal, let normalNode {
                let sampleNormal = TextureNode(normalNode.texture, uvNode: sampleUV).xyz
                let normalDiff = centerNormal.dot(sampleNormal)
                let normalSim = normalDiff.max(ConstNode(float: 0)).pow(normalPhiNode)
                weight = weight.mul(normalSim)
            }
            denoised = denoised.add(sampleColor.xyz.mul(weight))
            totalWeight = totalWeight.add(weight)
        }
        let result = denoised.div(totalWeight)
        let alpha = TextureNode(self.texture, uvNode: uvNode).w
        return result.vec4(alpha)
    }
}
extension TextureNode {
    /// Applies a luminance-edge FXAA-style anti-aliasing filter to a texture node.
    public func fxaa() -> Node {
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let lumWeights = Vector3Node(0.2126, 0.7152, 0.0722)
        func sample(_ x: Float, _ y: Float) -> Node {
            TextureNode(self.texture, uvNode: uvNode.add(texel.mul(ConstNode(float: x).vec2(y))))
        }
        let center = sample(0, 0)
        let north = sample(0, 1)
        let south = sample(0, -1)
        let east = sample(1, 0)
        let west = sample(-1, 0)
        let centerL = center.xyz.dot(lumWeights)
        let northL = north.xyz.dot(lumWeights)
        let southL = south.xyz.dot(lumWeights)
        let eastL = east.xyz.dot(lumWeights)
        let westL = west.xyz.dot(lumWeights)
        let lumaMin = centerL.min(northL.min(southL).min(eastL.min(westL)))
        let lumaMax = centerL.max(northL.max(southL).max(eastL.max(westL)))
        let contrast = lumaMax.sub(lumaMin)
        let edgeX = westL.add(eastL).sub(centerL.mul(2)).abs()
        let edgeY = northL.add(southL).sub(centerL.mul(2)).abs()
        let blendX = sample(0.5, 0).add(sample(-0.5, 0)).mul(0.5)
        let blendY = sample(0, 0.5).add(sample(0, -0.5)).mul(0.5)
        let blended = edgeX.greaterThan(edgeY).select(blendX, blendY)
        let weight = contrast.mul(4).clamp(0, 1).mul(0.5)
        let filtered = center.mix(blended, weight)
        return contrast.lessThan(0.031).select(center, filtered)
    }
}
extension TextureNode {
    /// Applies a morphological luminance-edge anti-aliasing filter to a texture node.
    public func smaa() -> Node {
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let lumWeights = Vector3Node(0.2126, 0.7152, 0.0722)
        func sample(_ x: Float, _ y: Float) -> Node {
            TextureNode(self.texture, uvNode: uvNode.add(texel.mul(ConstNode(float: x).vec2(y))))
        }
        let center = sample(0, 0)
        let centerL = center.xyz.dot(lumWeights)
        var sum: Node = center.xyz
        var weights: Node = ConstNode(float: 1)
        var minL = centerL
        var maxL = centerL
        let neighbors: [(Float, Float, Float)] = [
            (-1, -1, 0.5), (0, -1, 1.0), (1, -1, 0.5),
            (-1, 0, 1.0), (1, 0, 1.0),
            (-1, 1, 0.5), (0, 1, 1.0), (1, 1, 0.5),
        ]
        for (x, y, weight) in neighbors {
            let tap = sample(x, y)
            let tapL = tap.xyz.dot(lumWeights)
            minL = minL.min(tapL)
            maxL = maxL.max(tapL)
            sum = sum.add(tap.xyz.mul(ConstNode(float: weight)))
            weights = weights.add(ConstNode(float: weight))
        }
        let contrast = maxL.sub(minL)
        let average = sum.div(weights)
        let weight = contrast.mul(2).clamp(0, 0.5)
        let filtered = center.xyz.mix(average, weight)
        return contrast.lessThan(0.031).select(center.xyz, filtered).vec4(center.w)
    }
}
extension TextureNode {
    /// Combines a current frame texture node with a previous frame texture node for an after-image trail.
    public func afterImage(
        _ previous: TextureNode,
        damp: Node? = nil,
    ) -> Node {
        let dampNode = damp ?? ConstNode(float: 0.96)
        let newTexel = TextureNode(self.texture, uvNode: self.uvNode)
        let oldTexel = TextureNode(previous.texture, uvNode: self.uvNode)
        let threshold = ConstNode(float: 0.1)
        let mask = oldTexel.xyz.sub(threshold).sign().max(ConstNode(float: 0))
        let fadedOld = oldTexel.mul(dampNode.mul(mask))
        return newTexel.max(fadedOld)
    }
}
extension TextureNode {
    /// Combines left and right texture nodes using alternating scanline rows for a parallax barrier display.
    public func parallaxBarrierPass(_ right: TextureNode) -> Node {
        let uvNode = self.uvNode
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let row = uvNode.y.mul(ConstNode(float: height)).floor().mod(ConstNode(float: 2))
        let leftSample = TextureNode(self.texture, uvNode: uvNode)
        let rightSample = TextureNode(right.texture, uvNode: uvNode)
        return row.greaterThan(ConstNode(float: 1)).select(leftSample, rightSample)
    }
}
extension TextureNode {
    /// Combines left and right texture nodes side by side for a stereoscopic display.
    public func stereoPass(_ right: TextureNode) -> Node {
        let uvNode = self.uvNode
        let isLeft = uvNode.x.lessThan(ConstNode(float: 0.5))
        let localU = isLeft.select(uvNode.x.mul(2), uvNode.x.sub(0.5).mul(2))
        let localUV = localU.vec2(uvNode.y)
        let leftSample = TextureNode(self.texture, uvNode: localUV)
        let rightSample = TextureNode(right.texture, uvNode: localUV)
        return isLeft.select(leftSample, rightSample)
    }
}
extension TextureNode {
    /// Combines left and right texture nodes using anaglyph color matrices.
    public func anaglyphPass(
        _ right: TextureNode,
        algorithm: AnaglyphAlgorithm = .DUBOIS,
        colorMode: AnaglyphColorMode = .RED_CYAN,
    ) -> Node {
        let uvNode = self.uvNode
        let leftColor = TextureNode(self.texture, uvNode: uvNode)
        let rightColor = TextureNode(right.texture, uvNode: uvNode)
        let (lm, rm) = (algorithm).anaglyphMatrices(colorMode)
        func row(_ m: [Float], _ base: Node, _ row: Int) -> Node {
            base.x.mul(m[row * 3]).add(base.y.mul(m[row * 3 + 1])).add(base.z.mul(m[row * 3 + 2]))
        }
        let red = row(lm, leftColor, 0).add(row(rm, rightColor, 0))
        let green = row(lm, leftColor, 1).add(row(rm, rightColor, 1))
        let blue = row(lm, leftColor, 2).add(row(rm, rightColor, 2))
        let color = red.vec3(green, blue).clamp(ConstNode(float: 0), ConstNode(float: 1))
        return color.vec4(leftColor.w)
    }
}

extension Array where Element == Float {
    fileprivate func anaglyphSpec(_ g: [Float] = [0, 0, 0], _ b: [Float] = [0, 0, 0]) -> [Float] {
        self + g + b
    }
}

private let anaglyphLum: [Float] = [0.299, 0.587, 0.114]

extension AnaglyphAlgorithm {
    fileprivate func anaglyphMatrices(_ mode: AnaglyphColorMode) -> ([Float], [Float]) {
        let L = anaglyphLum
        switch (self, mode) {
        case (.TRUE, .RED_CYAN):
            return (([1, 0, 0]).anaglyphSpec(), ([0, 0, 0]).anaglyphSpec(L, L))
        case (.TRUE, .MAGENTA_CYAN):
            return (([1, 0, 0]).anaglyphSpec([0, 0, 0], [0, 0, 0.5]), ([0, 0, 0]).anaglyphSpec(L, [0, 0, 0.5]))
        case (.TRUE, .MAGENTA_GREEN):
            return (([1, 0, 0]).anaglyphSpec([0, 0, 0], L), ([0, 0, 0]).anaglyphSpec(L))
        case (.GREY, .RED_CYAN):
            return ((L).anaglyphSpec(), ([0, 0, 0]).anaglyphSpec(L, L))
        case (.GREY, .MAGENTA_CYAN):
            return (
                (L).anaglyphSpec([0, 0, 0], [0.15, 0.29, 0.06]), ([0, 0, 0]).anaglyphSpec(L, [0.15, 0.29, 0.06]),
            )
        case (.GREY, .MAGENTA_GREEN):
            return ((L).anaglyphSpec([0, 0, 0], L), ([0, 0, 0]).anaglyphSpec(L))
        case (.COLOUR, .RED_CYAN):
            return (([1, 0, 0]).anaglyphSpec(), ([0, 0, 0]).anaglyphSpec([0, 1, 0], [0, 0, 1]))
        case (.COLOUR, .MAGENTA_CYAN):
            return (
                ([1, 0, 0]).anaglyphSpec([0, 0, 0], [0, 0, 0.5]), ([0, 0, 0]).anaglyphSpec([0, 1, 0], [0, 0, 0.5]),
            )
        case (.COLOUR, .MAGENTA_GREEN):
            return (([1, 0, 0]).anaglyphSpec([0, 0, 0], [0, 0, 1]), ([0, 0, 0]).anaglyphSpec([0, 1, 0]))
        case (.HALF_COLOUR, .RED_CYAN):
            return ((L).anaglyphSpec(), ([0, 0, 0]).anaglyphSpec([0, 1, 0], [0, 0, 1]))
        case (.HALF_COLOUR, .MAGENTA_CYAN):
            return (
                (L).anaglyphSpec([0, 0, 0], [0.15, 0.29, 0.06]),
                ([0, 0, 0]).anaglyphSpec([0, 1, 0], [0.15, 0.29, 0.06]),
            )
        case (.HALF_COLOUR, .MAGENTA_GREEN):
            return ((L).anaglyphSpec([0, 0, 0], L), ([0, 0, 0]).anaglyphSpec([0, 1, 0]))
        case (.DUBOIS, .RED_CYAN):
            return (
                ([0.4561, 0.500484, 0.176381]).anaglyphSpec(
                    [-0.0400822, -0.0378246, -0.0157589],
                    [-0.0152161, -0.0205971, -0.00546856],
                ),
                ([-0.0434706, -0.0879388, -0.00155529]).anaglyphSpec(
                    [0.378476, 0.73364, -0.0184503],
                    [-0.0721527, -0.112961, 1.2264],
                ),
            )
        case (.DUBOIS, .MAGENTA_CYAN):
            return (
                ([0.4561, 0.500484, 0.176381]).anaglyphSpec(
                    [-0.0400822, -0.0378246, -0.0157589],
                    [0.088, 0.088, -0.003],
                ),
                ([-0.0434706, -0.0879388, -0.00155529]).anaglyphSpec(
                    [0.378476, 0.73364, -0.0184503],
                    [0.088, 0.088, 0.613],
                ),
            )
        case (.DUBOIS, .MAGENTA_GREEN):
            return (
                ([0.4561, 0.500484, 0.176381]).anaglyphSpec([0, 0, 0], [-0.0434706, -0.0879388, -0.00155529]),
                ([0, 0, 0]).anaglyphSpec([0.378476 + 0.4561, 0.73364 + 0.500484, -0.0184503 + 0.176381]),
            )
        case (.OPTIMISED, .RED_CYAN):
            return (([0, 0.7, 0.3]).anaglyphSpec(), ([0, 0, 0]).anaglyphSpec([0, 1, 0], [0, 0, 1]))
        case (.OPTIMISED, .MAGENTA_CYAN):
            return (
                ([0, 0.7, 0.3]).anaglyphSpec([0, 0, 0], [0, 0, 0.5]),
                ([0, 0, 0]).anaglyphSpec([0, 1, 0], [0, 0, 0.5]),
            )
        case (.OPTIMISED, .MAGENTA_GREEN):
            return (([0, 0.7, 0.3]).anaglyphSpec([0, 0, 0], [0, 0, 1]), ([0, 0, 0]).anaglyphSpec([0, 1, 0]))
        case (.COMPROMISE, .RED_CYAN):
            return (
                ([0.439, 0.447, 0.148]).anaglyphSpec(),
                ([0, 0, 0]).anaglyphSpec([0.095, 0.934, 0.005], [0.018, 0.028, 1.057]),
            )
        case (.COMPROMISE, .MAGENTA_CYAN):
            return (
                ([0.439, 0.447, 0.148]).anaglyphSpec([0, 0, 0], [0.009, 0.014, 0.074]),
                ([0, 0, 0]).anaglyphSpec([0.095, 0.934, 0.005], [0.009, 0.014, 0.528]),
            )
        case (.COMPROMISE, .MAGENTA_GREEN):
            return (
                ([0.439, 0.447, 0.148]).anaglyphSpec([0, 0, 0], [0.018, 0.028, 1.057]),
                ([0, 0, 0]).anaglyphSpec([0.095 + 0.439, 0.934 + 0.447, 0.005 + 0.148]),
            )
        }
    }
}
extension TextureNode {
    /// Applies a depth-based disc blur to a color texture node.
    public func dof(
        depthNode: TextureNode,
        focusDistance: Node? = nil,
        bokehScale: Node? = nil,
    ) -> Node {
        let focus = focusDistance ?? ConstNode(float: 0.5)
        let scale = bokehScale ?? ConstNode(float: 1)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let center = TextureNode(self.texture, uvNode: uvNode)
        let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
        let coc = centerDepth.sub(focus).abs().mul(scale).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let radius = coc.mul(ConstNode(float: 4)).max(ConstNode(float: 0))
        var sum: Node = center.xyz
        var weightSum: Node = ConstNode(float: 1)
        for i in 0..<8 {
            let angle = Float(i) * (2 * Float.pi / 8)
            let offset = ConstNode(float: angle).cos().vec2(ConstNode(float: angle).sin()).mul(radius).mul(texel)
            let sampleUV = uvNode.add(offset)
            let sampleColor = TextureNode(self.texture, uvNode: sampleUV)
            let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
            let sampleCoc = sampleDepth.sub(focus).abs().mul(scale).clamp(ConstNode(float: 0), ConstNode(float: 1))
            let weight = coc.mul(sampleCoc).mul(0.125)
            sum = sum.add(sampleColor.xyz.mul(weight))
            weightSum = weightSum.add(weight)
        }
        return sum.div(weightSum).vec4(center.w)
    }
}
extension TextureNode {
    /// Applies radial god-ray accumulation toward a sun position over a texture node.
    public func godrays(
        sunPosition: Node? = nil,
        density: Node? = nil,
        decay: Node? = nil,
        weight: Node? = nil,
        exposure: Node? = nil,
        samples: Int = 16,
    ) -> Node {
        let sun = sunPosition ?? Vector2Node(0.5, 0.5)
        let densityNode = density ?? ConstNode(float: 1)
        let decayNode = decay ?? ConstNode(float: 0.9)
        let weightNode = weight ?? ConstNode(float: 0.4)
        let exposureNode = exposure ?? ConstNode(float: 0.6)
        let uvNode = self.uvNode
        let delta = sun.sub(uvNode).mul(densityNode).div(ConstNode(float: Float(Swift.max(samples, 1))))
        var coord = uvNode
        var illuminationDecay: Node = ConstNode(float: 1)
        var accumulation: Node = ConstNode(float: 0).vec3()
        for _ in 0..<Swift.max(samples, 1) {
            coord = coord.add(delta)
            let tap = TextureNode(self.texture, uvNode: coord).xyz
            let contribution = tap.mul(illuminationDecay).mul(weightNode)
            accumulation = accumulation.add(contribution)
            illuminationDecay = illuminationDecay.mul(decayNode)
        }
        let base = TextureNode(self.texture, uvNode: uvNode)
        let rays = accumulation.div(ConstNode(float: Float(Swift.max(samples, 1)))).mul(exposureNode)
        return base.xyz.add(rays).vec4(base.w)
    }
}
extension TextureNode {
    /// Applies a sharpened spatial upscale filter to a texture node.
    public func fsr1(sharpness: Node? = nil) -> Node {
        let sharp = sharpness ?? ConstNode(float: 0.5)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        func sample(_ x: Float, _ y: Float) -> Node {
            TextureNode(self.texture, uvNode: uvNode.add(texel.mul(ConstNode(float: x).vec2(y))))
        }
        let center = sample(0, 0)
        let north = sample(0, 1)
        let south = sample(0, -1)
        let east = sample(1, 0)
        let west = sample(-1, 0)
        let cross = north.xyz.add(south).add(east).add(west).mul(0.25)
        let sharpened = center.xyz.add(center.xyz.sub(cross).mul(sharp))
        return sharpened.max(ConstNode(float: 0).vec3()).vec4(center.w)
    }
}
extension TextureNode {
    /// Blends current and history texture frames using a configurable damp factor.
    public func temporalReproject(
        history: TextureNode,
        damp: Node? = nil,
    ) -> Node {
        let dampNode = damp ?? ConstNode(float: 0.9)
        let uvNode = self.uvNode
        let currentColor = TextureNode(self.texture, uvNode: uvNode)
        let historyColor = TextureNode(history.texture, uvNode: uvNode)
        let blend = ConstNode(float: 1).sub(dampNode).clamp(ConstNode(float: 0), ConstNode(float: 1))
        return historyColor.mix(currentColor, blend)
    }
}
extension TextureNode {
    /// Applies a temporal anti-aliasing upscale blend between current and history texture nodes.
    public func taau(
        history: TextureNode,
        damp: Node? = nil,
    ) -> Node {
        let dampNode = damp ?? ConstNode(float: 0.9)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let center = TextureNode(self.texture, uvNode: uvNode)
        var minColor = center.xyz
        var maxColor = center.xyz
        for x in [-1.0, 0.0, 1.0] {
            for y in [-1.0, 0.0, 1.0] {
                if x == 0 && y == 0 { continue }
                let sample = TextureNode(self.texture, uvNode: uvNode.add(texel.mul(Vector2Node(Float(x), Float(y)))))
                minColor = minColor.min(sample.xyz)
                maxColor = maxColor.max(sample.xyz)
            }
        }
        let historyColor = TextureNode(history.texture, uvNode: uvNode).xyz.clamp(minColor, maxColor)
        let blend = ConstNode(float: 1).sub(dampNode).clamp(ConstNode(float: 0), ConstNode(float: 1))
        let color = historyColor.mix(center.xyz, blend)
        return color.vec4(center.w)
    }
}
extension TextureNode {
    /// Applies temporal reprojection anti-aliasing with neighborhood color clamping.
    public func traa(
        history: TextureNode,
        damp: Node? = nil,
    ) -> Node {
        self.taau(history: history, damp: damp)
    }
}
extension TextureNode {
    /// Applies recurrent denoising by combining a denoised frame with an optional history texture.
    public func recurrentDenoise(
        depthNode: TextureNode,
        normalNode: TextureNode? = nil,
        history: TextureNode? = nil,
        radius: Int = 5,
    ) -> Node {
        let filtered = self.denoise(depthNode: depthNode, normalNode: normalNode, radius: radius)
        guard let history else { return filtered }
        let historyColor = TextureNode(history.texture, uvNode: self.uvNode)
        return historyColor.mix(filtered, ConstNode(float: 0.9))
    }
}
extension TextureNode {
    /// Applies pixelation and color posterization to a texture node.
    public func retroPass(
        pixelSize: Int = 4,
        colorLevels: Node? = nil,
    ) -> Node {
        let size = Swift.max(pixelSize, 1)
        let levels = (colorLevels ?? ConstNode(float: 16)).max(ConstNode(float: 2))
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let grid = Vector2Node(width / Float(size), height / Float(size))
        let snapped = uvNode.mul(grid).floor().add(0.5).div(grid)
        let sample = TextureNode(self.texture, uvNode: snapped)
        let quantized = sample.xyz.mul(levels).floor().div(levels)
        return quantized.vec4(sample.w)
    }
}
extension TextureNode {
    /// Composites weighted blended OIT accumulation and revealage textures over a beauty texture.
    public func oitPass(accum: TextureNode, revealage: TextureNode) -> Node {
        let uvNode = self.uvNode
        let beautySample = TextureNode(self.texture, uvNode: uvNode)
        let accumSample = TextureNode(accum.texture, uvNode: uvNode)
        let revealSample = TextureNode(revealage.texture, uvNode: uvNode)
        let accumAlpha = accumSample.w.max(ConstNode(float: 1e-5))
        let accumColor = accumSample.xyz.div(accumAlpha)
        let reveal = revealSample.x.clamp(ConstNode(float: 0), ConstNode(float: 1))
        let color = accumColor.mix(beautySample.xyz, reveal)
        return color.vec4(beautySample.w)
    }
}
extension TextureNode {
    /// Applies a depth- and normal-aware screen-space global illumination bounce over texture nodes.
    public func ssgi(
        depthNode: TextureNode,
        normalNode: TextureNode,
        radius: Node? = nil,
        intensity: Node? = nil,
    ) -> Node {
        let radiusNode = radius ?? ConstNode(float: 4)
        let intensityNode = intensity ?? ConstNode(float: 0.5)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let center = TextureNode(self.texture, uvNode: uvNode)
        let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
        let centerNormal = TextureNode(normalNode.texture, uvNode: uvNode).xyz
        var indirect: Node = ConstNode(float: 0).vec3()
        var weightSum: Node = ConstNode(float: 0)
        for i in 0..<8 {
            let angle = Float(i) * (2 * Float.pi / 8)
            let offset = ConstNode(float: angle).cos().vec2(ConstNode(float: angle).sin()).mul(radiusNode).mul(texel)
            let sampleUV = uvNode.add(offset)
            let sampleColor = TextureNode(self.texture, uvNode: sampleUV)
            let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
            let sampleNormal = TextureNode(normalNode.texture, uvNode: sampleUV).xyz
            let depthDiff = sampleDepth.sub(centerDepth).abs()
            let depthWeight = ConstNode(float: 1).sub(depthDiff.mul(ConstNode(float: 10))).max(ConstNode(float: 0))
            let normalWeight = centerNormal.dot(sampleNormal).max(ConstNode(float: 0))
            let weight = depthWeight.mul(normalWeight).mul(0.125)
            indirect = indirect.add(sampleColor.xyz.mul(weight))
            weightSum = weightSum.add(weight)
        }
        let safeWeight = weightSum.max(ConstNode(float: 1e-4))
        return center.xyz.add(indirect.div(safeWeight).mul(intensityNode)).vec4(center.w)
    }
}
extension TextureNode {
    /// Applies a depth-thickness screen-space subsurface scattering tint over texture nodes.
    public func sss(
        depthNode: TextureNode,
        thickness: Node? = nil,
        tint: Node? = nil,
    ) -> Node {
        let thicknessNode = thickness ?? ConstNode(float: 0.05)
        let tintNode = tint ?? Vector3Node(1, 0.3, 0.1)
        let uvNode = self.uvNode
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let texel = Vector2Node(1 / width, 1 / height)
        let center = TextureNode(self.texture, uvNode: uvNode)
        let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
        var scattered: Node = ConstNode(float: 0).vec3()
        var weightSum: Node = ConstNode(float: 0)
        for i in 0..<8 {
            let angle = Float(i) * (2 * Float.pi / 8)
            let offset = ConstNode(float: angle).cos().vec2(ConstNode(float: angle).sin()).mul(ConstNode(float: 4)).mul(
                texel
            )
            let sampleUV = uvNode.add(offset)
            let sampleColor = TextureNode(self.texture, uvNode: sampleUV)
            let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
            let depthDelta = sampleDepth.sub(centerDepth).max(ConstNode(float: 0))
            let weight = ConstNode(float: 1).sub(depthDelta.div(thicknessNode)).max(ConstNode(float: 0)).mul(0.125)
            scattered = scattered.add(sampleColor.xyz.mul(weight))
            weightSum = weightSum.add(weight)
        }
        let safeWeight = weightSum.max(ConstNode(float: 1e-4))
        let scatter = scattered.div(safeWeight).mul(tintNode)
        return center.xyz.mul(0.5).add(scatter.mul(0.5)).vec4(center.w)
    }
}
