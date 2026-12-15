import CoreGraphics
import Foundation
extension Node {
    fileprivate func flooredMod(_ y: Node) -> Node {
        self.sub(y.mul(self.div(y).floor()))
    }
}

// MARK: - Alpha premultiplication
extension Node {
    /// Scales the RGB channels of a color by its alpha channel.
    public func premultiplyAlpha() -> Node {
        self.rgb.mul(self.a).vec4(self.a)
    }
}
extension Node {
    /// Divides the RGB channels of a color by its alpha channel.
    public func unpremultiplyAlpha() -> Node {
        let unpremultiplied = self.rgb.div(self.a).vec4(self.a)
        return self.a.equal(ConstNode(float: 0)).select(Vector4Node(), unpremultiplied)
    }
}

// MARK: - UV transforms
extension Node {
    /// Rotates UV coordinates around a center point in radians.
    public func rotateUV(_ rotation: Node, _ center: Node? = nil) -> Node {
        let centerNode = center ?? Vector2Node(0.5, 0.5)
        return self.sub(centerNode).rotate(rotation).add(centerNode)
    }
}
extension Node {
    /// Applies a spherical warp to UV coordinates.
    public func spherizeUV(_ strength: Node, _ center: Node? = nil) -> Node {
        let centerNode = center ?? Vector2Node(0.5, 0.5)
        let delta = self.sub(centerNode)
        let delta2 = delta.dot(delta)
        let delta4 = delta2.mul(delta2)
        let deltaOffset = delta4.mul(strength)
        return self.add(delta.mul(deltaOffset))
    }
}

// MARK: - Procedural patterns
extension Node {
    /// Creates a 2x2 checkerboard pattern from this UV coordinate node.
    public func checker() -> Node {
        let doubled = self.mul(2.0)
        let cx = doubled.x.floor()
        let cy = doubled.y.floor()
        return cx.add(cy).flooredMod(ConstNode(float: 2)).sign()
    }
}

// MARK: - Equirectangular mapping
extension Node {
    /// Computes equirectangular UV coordinates from this direction vector node.
    public func equirectUV() -> Node {
        let zero = ConstNode(float: 0)
        let angle = self.x.equal(Float(0)).and(self.z.equal(Float(0))).select(zero, self.z.atan(self.x))
        let u = angle.mul(Float(1) / (Float.pi * 2)).add(0.5)
        let v = self.y.clamp(Float(-1), Float(1)).asin().mul(Float(1) / Float.pi).add(0.5)
        return u.vec2(v)
    }

    /// Computes a direction vector from this equirectangular UV coordinate node.
    public func equirectDirection() -> Node {
        let theta = self.x.sub(0.5).mul(Float.pi * 2)
        let phi = self.y.sub(0.5).mul(Float.pi)
        let cosPhi = phi.cos()
        let x = cosPhi.mul(theta.cos())
        let y = phi.sin()
        let z = cosPhi.mul(theta.sin())
        return x.vec3(y, z)
    }
}

// MARK: - Sprite sheets
extension Node {
    /// Computes texture coordinates for an animated sprite sheet.
    public func spritesheetUV(_ uvNode: Node? = nil, _ frameNode: Node? = nil) -> Node {
        let coords = uvNode ?? UVNode()
        let frame = frameNode ?? ConstNode(float: 0)
        let width = self.x
        let height = self.y
        let frameNum = frame.flooredMod(width.mul(height)).floor()
        let column = frameNum.flooredMod(width)
        let row = height.sub(frameNum.add(1).div(width).ceil())
        let scale = self.reciprocal()
        let uvFrameOffset = column.vec2(row)
        return coords.add(uvFrameOffset).mul(scale)
    }
}

// MARK: - Post-processing utilities
extension Node {
    /// Computes interleaved gradient noise from a 2D position.
    public func interleavedGradientNoise() -> Node {
        ConstNode(float: 52.9829189).mul(self.dot(Vector2Node(0.06711056, 0.00583715)).fract()).fract()
    }
}
extension Node {
    /// Returns a Vogel disk sample point for a sample index and rotation angle.
    public func vogelDiskSample(_ samplesCount: Node, _ phi: Node) -> Node {
        let goldenAngle = ConstNode(float: 2.399963229728653)
        let r = self.float().add(0.5).div(samplesCount.float()).sqrt()
        let theta = self.float().mul(goldenAngle).add(phi)
        return theta.cos().vec2(theta.sin()).mul(r)
    }
}
extension Node {
    /// Computes a screen-space UV position from a view-space position.
    public func getScreenPosition(_ projectionMatrix: Node) -> Node {
        let sampleClipPos = projectionMatrix.mul(self.vec4(1.0))
        let sampleUv = sampleClipPos.xy.div(sampleClipPos.w).mul(0.5).add(0.5)
        return sampleUv.x.vec2(sampleUv.y.oneMinus())
    }
}
extension Node {
    /// Converts a clip-space position into a screen-space UV position.
    public func getScreenPositionFromClip() -> Node {
        let screen = self.xy.div(self.w).mul(0.5).add(0.5)
        return screen.x.vec2(screen.y.oneMinus())
    }
}
