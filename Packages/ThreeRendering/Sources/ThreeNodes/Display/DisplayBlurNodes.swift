import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures
extension TextureNode {
    /// Applies a multi-sample motion blur to a texture node.
    public func motionBlur(_ velocity: Node, _ numSamples: Int = 16) -> Node {
        let samples = Swift.max(1, numSamples)
        let baseUV = UVNode()
        func sampleAt(_ coordinate: Node) -> Node {
            TextureNode(self.texture, uvNode: coordinate)
        }
        let first = sampleAt(baseUV)
        if samples == 1 { return first }
        var sum: Node = first
        for index in 1..<samples {
            let fraction: Float = Float(index) / Float(samples - 1)
            let centered: Node = ConstNode(float: fraction).sub(ConstNode(float: 0.5))
            let offset: Node = velocity.mul(centered)
            sum = sum.add(sampleAt(baseUV.add(offset)))
        }
        return sum.div(ConstNode(float: Float(samples)))
    }
}
extension TextureNode {
    /// Applies a lens dirt effect by multiplying blurred scene color and a dirt texture.
    public func lensDirt(
        _ dirtTextureNode: TextureNode,
        _ intensity: Node? = nil,
        aspect: Float = 1,
    ) -> Node {
        let intensityNode = intensity ?? ConstNode(float: 1)
        let targetUV = self.uvNode
        let dirtWidth = Float(dirtTextureNode.texture?.width ?? 1)
        let dirtHeight = Float(dirtTextureNode.texture?.height ?? 1)
        let dirtAspect = Swift.max(dirtWidth / Swift.max(dirtHeight, 1), 1e-6)
        let ratio = aspect / dirtAspect
        let dirtUV = targetUV.sub(ConstNode(float: 0.5))
            .mul(Vector2Node(Swift.min(ratio, 1), Swift.min(1 / ratio, 1)))
            .add(ConstNode(float: 0.5))
        let dirt = TextureNode(dirtTextureNode.texture, uvNode: dirtUV).xyz
        let scene = TextureNode(self.texture, uvNode: targetUV).xyz
        return dirt.mul(scene).mul(intensityNode).vec4(1.0)
    }
}
extension TextureNode {
    /// Applies a random-tap hash blur to a texture node.
    public func hashBlur(
        _ bluramount: Node? = nil,
        repeats: Int = 45,
        premultipliedAlpha: Bool = false,
    ) -> Node {
        let amount = bluramount ?? ConstNode(float: 0.1)
        let targetUV = self.uvNode
        let count = Swift.max(1, repeats)
        let twoPi: Float = 6.283185307179586
        func tap(_ coordinate: Node) -> Node {
            TextureNode(self.texture, uvNode: coordinate)
        }
        var sum: Node?
        for index in 0..<count {
            let angle = ConstNode(float: twoPi * Float(index) / Float(count))
            let seed = ConstNode(float: Float(index)).vec2(targetUV.x.add(targetUV.y)).dot(
                Vector2Node(12.9898, 78.233)
            )
            let random = seed.sin().mul(43758.5453).fract()
            let radius = random.add(amount)
            let q = angle.cos().vec2(angle.sin()).mul(radius)
            let uv2 = targetUV.add(q.mul(amount))
            var sample = tap(uv2)
            if premultipliedAlpha {
                sample = sample.mul(sample.a)
            }
            if let existing = sum {
                sum = existing.add(sample)
            } else {
                sum = sample
            }
        }
        var result = (sum ?? tap(targetUV)).div(ConstNode(float: Float(count)))
        if premultipliedAlpha {
            let alpha = result.a.max(ConstNode(float: 1e-5))
            result = result.xyz.div(alpha).vec4(result.a)
        }
        return result
    }
}
extension TextureNode {
    /// Applies a single-pass box blur to a texture node.
    public func boxBlur(
        size: Int = 1,
        separation: Int = 1,
        premultipliedAlpha: Bool = false,
    ) -> Node {
        let targetUV = self.uvNode
        let kernel = Swift.max(0, size)
        let sep = Float(Swift.max(separation, 1))
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let pixelStep = Vector2Node(1 / width, 1 / height)
        func tap(_ coordinate: Node) -> Node {
            var sample: Node = TextureNode(self.texture, uvNode: coordinate)
            if premultipliedAlpha { sample = sample.mul(sample.a) }
            return sample
        }
        var sum: Node?
        var count = 0
        for i in -kernel...kernel {
            for j in -kernel...kernel {
                let offset = ConstNode(float: Float(i)).vec2(ConstNode(float: Float(j))).mul(pixelStep).mul(
                    ConstNode(float: sep)
                )
                let sample = tap(targetUV.add(offset))
                sum = sum.map { $0.add(sample) } ?? sample
                count += 1
            }
        }
        var result = (sum ?? tap(targetUV)).div(ConstNode(float: Float(Swift.max(count, 1))))
        if premultipliedAlpha {
            let alpha = result.a.max(ConstNode(float: 1e-5))
            result = result.xyz.div(alpha).vec4(result.a)
        }
        return result
    }
}
extension TextureNode {
    /// Applies a radial screen-space blur around a center point.
    public func radialBlur(
        center: Node? = nil,
        weight: Float = 0.9,
        decay: Float = 0.95,
        count: Int = 32,
        exposure: Float = 5,
        premultipliedAlpha: Bool = false,
    ) -> Node {
        let centerNode = center ?? Vector2Node(0.5, 0.5)
        let baseUV = self.uvNode
        let samples = Swift.max(1, count)
        let weightNode = ConstNode(float: weight)
        let decayNode = ConstNode(float: decay)
        func tap(_ coordinate: Node) -> Node {
            var sample: Node = TextureNode(self.texture, uvNode: coordinate)
            if premultipliedAlpha { sample = sample.mul(sample.a) }
            return sample
        }
        let base = tap(baseUV)
        let offset = centerNode.sub(baseUV).div(ConstNode(float: Float(samples)))
        let noiseSeed = baseUV.dot(Vector2Node(12.9898, 78.233))
        let noise = noiseSeed.sin().mul(43758.5453).fract()
        var currentUV: Node = baseUV.add(offset.mul(noise))
        var w: Node = weightNode
        var blur: Node?
        for _ in 0..<samples {
            currentUV = currentUV.add(offset)
            let sample = tap(currentUV).mul(w)
            blur = blur.map { $0.add(sample) } ?? sample
            w = w.mul(decayNode)
        }
        var result = (blur ?? tap(baseUV)).div(ConstNode(float: Float(samples))).mul(ConstNode(float: exposure))
        let color = result.mix(base.mul(ConstNode(float: 2)), ConstNode(float: 0.5))
        result = color
        if premultipliedAlpha {
            let alpha = result.a.max(ConstNode(float: 1e-5))
            result = result.xyz.div(alpha).vec4(result.a)
        }
        return result
    }
}
extension TextureNode {
    /// Applies one separable Gaussian blur pass to a texture node.
    public func gaussianBlur(
        _ directionNode: Node? = nil,
        sigma: Int = 4,
        premultipliedAlpha: Bool = false,
    ) -> Node {
        let uvNode = self.uvNode
        let direction = directionNode ?? Vector2Node(1, 0)
        let kernelSize = Swift.max(1, 3 + 2 * sigma)
        let sigmaValue = Float(kernelSize) / 3
        var coefficients: [Float] = [1]
        var sum: Float = 1
        for i in 1..<kernelSize {
            let w = Foundation.exp(-0.5 * Float(i * i) / (sigmaValue * sigmaValue))
            coefficients.append(w)
            sum += 2 * w
        }
        coefficients = coefficients.map { $0 / sum }
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let invSize = Vector2Node(1 / width, 1 / height)
        func tap(_ coordinate: Node) -> Node {
            var sample: Node = TextureNode(self.texture, uvNode: coordinate)
            if premultipliedAlpha { sample = sample.mul(sample.a) }
            return sample
        }
        var diffuse = tap(uvNode).mul(ConstNode(float: coefficients[0]))
        for i in 1..<kernelSize {
            let uvOffset = direction.mul(invSize.mul(ConstNode(float: Float(i))))
            let sample = tap(uvNode.add(uvOffset)).add(tap(uvNode.sub(uvOffset))).mul(ConstNode(float: coefficients[i]))
            diffuse = diffuse.add(sample)
        }
        if premultipliedAlpha {
            let alpha = diffuse.a.max(ConstNode(float: 1e-5))
            return diffuse.xyz.div(alpha).vec4(diffuse.a)
        }
        return diffuse
    }
}
extension TextureNode {
    /// Deprecated premultiplied-alpha Gaussian blur wrapper.
    public func premultipliedGaussianBlur(_ directionNode: Node? = nil, sigma: Int = 4) -> Node {
        self.gaussianBlur(directionNode, sigma: sigma, premultipliedAlpha: true)
    }
}
extension TextureNode {
    /// Applies one separable bilateral blur pass to a texture node.
    public func bilateralBlur(
        direction: Node? = nil,
        sigma: Int = 4,
        sigmaColor: Float = 0.1,
    ) -> Node {
        let uvNode = self.uvNode
        let directionNode = direction ?? Vector2Node(1, 0)
        let kernelSize = Swift.max(1, sigma * 2 + 3)
        let sigmaSpatial = Float(kernelSize) / 3
        var spatial: [Float] = [1]
        var sum: Float = 1
        for i in 1..<kernelSize {
            let w = Foundation.exp(-0.5 * Float(i * i) / (sigmaSpatial * sigmaSpatial))
            spatial.append(w)
            sum += 2 * w
        }
        spatial = spatial.map { $0 / sum }
        let width = Swift.max(Float(self.texture?.width ?? 1), 1)
        let height = Swift.max(Float(self.texture?.height ?? 1), 1)
        let invSize = Vector2Node(1 / width, 1 / height)
        let lumWeights = Vector3Node(0.2126, 0.7152, 0.0722)
        func sample(_ coordinate: Node) -> Node {
            TextureNode(self.texture, uvNode: coordinate)
        }
        func luma(_ color: Node) -> Node {
            color.xyz.dot(lumWeights)
        }
        let center = sample(uvNode)
        let centerLum = luma(center)
        var weightSum: Node = ConstNode(float: spatial[0])
        var colorSum: Node = center.mul(ConstNode(float: spatial[0]))
        let colorFactor = ConstNode(float: -0.5 / (sigmaColor * sigmaColor))
        for i in 1..<kernelSize {
            let offset = directionNode.mul(invSize.mul(ConstNode(float: Float(i))))
            let sample1 = sample(uvNode.add(offset))
            let sample2 = sample(uvNode.sub(offset))
            let diff1 = luma(sample1).sub(centerLum).abs()
            let diff2 = luma(sample2).sub(centerLum).abs()
            let w1 = ConstNode(float: spatial[i]).mul(diff1.mul(diff1).mul(colorFactor).exp())
            let w2 = ConstNode(float: spatial[i]).mul(diff2.mul(diff2).mul(colorFactor).exp())
            colorSum = colorSum.add(sample1.mul(w1)).add(sample2.mul(w2))
            weightSum = weightSum.add(w1).add(w2)
        }
        return colorSum.div(weightSum.max(ConstNode(float: 0.0001)))
    }
}
