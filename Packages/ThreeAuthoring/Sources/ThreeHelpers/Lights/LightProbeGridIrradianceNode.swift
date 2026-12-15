import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeTextures

/// Padding texels at each boundary of every light probe atlas sub-volume.
public let ATLAS_PADDING: Int = 1
extension LightProbeGrid {
    /// Evaluates the irradiance of a baked `LightProbeGrid` at a world position and normal.
    public func lightProbeGridIrradiance(position: Node, normal: Node) -> Node {
        let minNode = Node.uniform(self.boundingBox.min)
        let maxNode = Node.uniform(self.boundingBox.max)
        let resNode = Node.uniform(self.resolution)
        let intensityNode = Node.uniform(self.intensity)
        let range = maxNode.sub(minNode)
        let spacing = range.div(resNode)
        let samplePos = position.add(normal.mul(spacing).mul(0.5))
        let halfTexel = ConstNode(float: 0.5).vec3().div(resNode)
        let uvw = samplePos.sub(minNode).div(range).clamp(halfTexel, halfTexel.oneMinus())
        let atlas = (self.texture ?? Texture()).texture3D(uvw)
        let nz = resNode.z
        let padding = ConstNode(float: Float(ATLAS_PADDING))
        let paddedSlices = nz.add(padding.mul(2))
        let atlasDepth = paddedSlices.mul(7)
        let uvZBase = uvw.z.mul(nz).add(padding)
        let atlasTexture = atlas.texture ?? Texture()
        func slice(_ t: Float) -> Node {
            let coordinate = uvw.x.vec3(uvw.y, uvZBase.add(paddedSlices.mul(t)).div(atlasDepth))
            return atlasTexture.texture3D(coordinate)
        }
        let s0 = slice(0)
        let s1 = slice(1)
        let s2 = slice(2)
        let s3 = slice(3)
        let s4 = slice(4)
        let s5 = slice(5)
        let s6 = slice(6)
        let c0 = s0.xyz
        let c1 = s0.w.vec3(s1.x, s1.y)
        let c2 = s1.z.vec3(s1.w, s2.x)
        let c3 = s2.y.vec3(s2.z, s2.w)
        let c4 = s3.xyz
        let c5 = s3.w.vec3(s4.x, s4.y)
        let c6 = s4.z.vec3(s4.w, s5.x)
        let c7 = s5.y.vec3(s5.z, s5.w)
        let c8 = s6.xyz
        let x = normal.x
        let y = normal.y
        let z = normal.z
        var result: Node = c0.mul(0.886227)
        result = result.add(c1.mul(y).mul(2.0 * 0.511664))
        result = result.add(c2.mul(z).mul(2.0 * 0.511664))
        result = result.add(c3.mul(x).mul(2.0 * 0.511664))
        result = result.add(c4.mul(x.mul(y)).mul(2.0 * 0.429043))
        result = result.add(c5.mul(y.mul(z)).mul(2.0 * 0.429043))
        result = result.add(c6.mul(z.mul(z).mul(0.743125).sub(0.247708)))
        result = result.add(c7.mul(x.mul(z)).mul(2.0 * 0.429043))
        result = result.add(c8.mul(x.mul(x).sub(y.mul(y)).mul(0.429043)))
        return result.max(ConstNode(float: 0).vec3()).mul(intensityNode)
    }
}

/// A native light-probe grid node wrapper that exposes grid irradiance sampling.
public final class LightProbeGridNode {
    /// The light probe grid sampled by this node.
    public let light: LightProbeGrid
    /// Selection priority for overlapping grids.
    public var priority: Int

    /// Creates a light-probe grid node.
    public init(_ light: LightProbeGrid) {
        self.light = light
        self.priority = light.priority
    }

    /// Tests whether this object is a light-probe grid node.
    public var isLightProbeGridNode: Bool { true }

    /// Returns the grid irradiance node at a world position and normal.
    public func irradiance(position: Node, normal: Node) -> Node {
        (light).lightProbeGridIrradiance(position: position, normal: normal)
    }
}
