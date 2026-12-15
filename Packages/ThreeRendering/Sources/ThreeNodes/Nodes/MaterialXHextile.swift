import CoreGraphics
import Foundation

private let HEXTILE_SQRT3_2 = Float(Foundation.sqrt(3.0)) * 2
private let HEXTILE_EPSILON: Float = 1e-6
private let HEXTILE_PI_OVER_180 = Float.pi / 180

extension Node {
    fileprivate func hextileToRadians() -> Node {
        self.mul(HEXTILE_PI_OVER_180)
    }
}

extension Node {
    fileprivate func hextileHash() -> Node {
        let x = self.x
        let y = self.y
        let p3Base = x.vec3(y, x)
        let p3Scaled = p3Base.mul(Vector3Node(0.1031, 0.103, 0.0973))
        let p3Fract = p3Scaled.fract()
        let p3YZX = p3Fract.y.vec3(p3Fract.z, p3Fract.x)
        let p3Offset = p3YZX.add(33.33)
        let p3 = p3Fract.add(p3Fract.dot(p3Offset))
        let lhs = p3.x.vec2(p3.x).add(p3.y.vec2(p3.z))
        let rhs = p3.z.vec2(p3.y)
        return lhs.mul(rhs).fract()
    }
}

extension Node {
    fileprivate func hextileSchlickGain(_ r: Node) -> Node {
        let rr = r.clamp(0.001, 0.999)
        let a = ConstNode(float: 1).div(rr).sub(2).mul(ConstNode(float: 1).sub(self.mul(2)))
        let low = self.div(a.add(1))
        let high = a.sub(self).div(a.sub(1))
        return low.mix(high, self.step(0.5))
    }
}

extension Node {
    fileprivate func hextileNormalizeBlendWeights() -> Node {
        let wx = self.x
        let wy = self.y
        let wz = self.z
        let sum = wx.add(wy).add(wz)
        return self.div(sum)
    }
}

extension Node {
    fileprivate func hextileRotate2d(sine: Node, cosine: Node) -> Node {
        cosine.mul(self.x).sub(sine.mul(self.y)).vec2(sine.mul(self.x).add(cosine.mul(self.y)))
    }
}

extension Node {
    fileprivate func hextileTileCenter() -> Node {
        let scaled = self.div(HEXTILE_SQRT3_2)
        let sx = scaled.x
        let sy = scaled.y
        return sx.add(sy.mul(0.5)).vec2(sy.mul(0.8660254))
    }
}
extension Node {
    /// Computes MaterialX hextile blend weights from luminance and tile weights.
    ///
    /// ```js
    /// const weights = mxHextileComputeBlendWeights( luminanceWeights, tileWeights, falloff );
    /// ```
    ///
    /// ```swift
    /// let weights = mxHextileComputeBlendWeights(luminanceWeights: l, tileWeights: t, falloff: f)
    /// ```
    public func mxHextileComputeBlendWeights(
        tileWeights: Node,
        falloff: Node,
    ) -> Node {
        let weighted = self.mul(tileWeights.pow(Vector3Node(7, 7, 7)))
        let normalized = (weighted).hextileNormalizeBlendWeights()
        let gained = (normalized.x).hextileSchlickGain(falloff).vec3(
            (normalized.y).hextileSchlickGain(falloff),
            (normalized.z).hextileSchlickGain(falloff),
        )
        let gainedNormalized = (gained).hextileNormalizeBlendWeights()
        let applyFalloff = falloff.sub(0.5).abs().step(HEXTILE_EPSILON)
        return normalized.mix(gainedNormalized, applyFalloff)
    }
}
extension Node {
    /// Computes three rotated/scaled hextile samples, derivatives, and blend weights.
    ///
    /// ```js
    /// const sample = mxHextileCoord( coord, rotation, rotationRange, scale, scaleRange, offset, offsetRange );
    /// ```
    ///
    /// ```swift
    /// let sample = mxHextileCoord(coord: c, rotation: r, rotationRange: rr, scale: s, scaleRange: sr, offset: o, offsetRange: or)
    /// ```
    public func mxHextileCoord(
        rotation: Node,
        rotationRange: Node,
        scale: Node,
        scaleRange: Node,
        offset: Node,
        offsetRange: Node,
    ) -> (coords: [Node], ddx: [Node], ddy: [Node], weights: Node) {
        let st = self.mul(HEXTILE_SQRT3_2)
        let stSkewed = st.x.add(st.y.mul(-0.57735027)).vec2(st.y.mul(1.15470054))
        let stFrac = stSkewed.fract()
        let tx = stFrac.x
        let ty = stFrac.y
        let tz = ConstNode(float: 1).sub(tx).sub(ty)
        let s = ConstNode(float: 0).sub(tz).step(0)
        let s2 = s.mul(2).sub(1)
        let w1 = ConstNode(float: 0).sub(tz).mul(s2)
        let w2 = s.sub(ty.mul(s2))
        let w3 = s.sub(tx.mul(s2))
        let baseId = stSkewed.floor()
        let oneMinusS = ConstNode(float: 1).sub(s)
        let id1 = baseId.add(s.vec2(s))
        let id2 = baseId.add(s.vec2(oneMinusS))
        let id3 = baseId.add(oneMinusS.vec2(s))
        let ctr1 = (id1).hextileTileCenter()
        let ctr2 = (id2).hextileTileCenter()
        let ctr3 = (id3).hextileTileCenter()
        let seedOffset = Vector2Node(0.12345, 0.12345)
        let rand1 = (id1.add(seedOffset)).hextileHash()
        let rand2 = (id2.add(seedOffset)).hextileHash()
        let rand3 = (id3.add(seedOffset)).hextileHash()
        let rr = (rotationRange.x).hextileToRadians().vec2((rotationRange.y).hextileToRadians())
        let rrMin = rr.x
        let rrMax = rr.y
        let randX = rand1.x.vec3(rand2.x, rand3.x)
        let rotations = rrMin.vec3(rrMin, rrMin).mix(rrMax.vec3(rrMax, rrMax), randX.mul(rotation))
        let randY = rand1.y.vec3(rand2.y, rand3.y)
        let scaleMin = scaleRange.x
        let scaleMax = scaleRange.y
        let randomScale = scaleMin.vec3(scaleMin, scaleMin).mix(scaleMax.vec3(scaleMax, scaleMax), randY)
        let scales = Vector3Node(1, 1, 1).mix(randomScale, s)
        let offsetMin = offsetRange.x
        let offsetMax = offsetRange.y
        let offset1 = offsetMin.vec2(offsetMin).mix(offsetMax.vec2(offsetMax), rand1.mul(offset))
        let offset2 = offsetMin.vec2(offsetMin).mix(offsetMax.vec2(offsetMax), rand2.mul(offset))
        let offset3 = offsetMin.vec2(offsetMin).mix(offsetMax.vec2(offsetMax), rand3.mul(offset))

        func sampleCoord(_ center: Node, _ randomOffset: Node, _ rotationValue: Node, _ sampleScale: Node) -> Node {
            let delta = self.sub(center)
            let rotated = (delta).hextileRotate2d(sine: rotationValue.sin(), cosine: rotationValue.cos())
            let safeScale = sampleScale.max(HEXTILE_EPSILON)
            return rotated.div(safeScale.vec2(safeScale)).add(center).add(randomOffset)
        }
        func sampleDerivative(_ derivative: Node, _ rotationValue: Node, _ sampleScale: Node) -> Node {
            let rotated = (derivative).hextileRotate2d(sine: rotationValue.sin(), cosine: rotationValue.cos())
            let safeScale = sampleScale.max(HEXTILE_EPSILON)
            return rotated.div(safeScale.vec2(safeScale))
        }

        let ddx = self.dFdx()
        let ddy = self.dFdy()
        let coords = [
            sampleCoord(ctr1, offset1, rotations.x, scales.x),
            sampleCoord(ctr2, offset2, rotations.y, scales.y),
            sampleCoord(ctr3, offset3, rotations.z, scales.z),
        ]
        let ddxOut = [
            sampleDerivative(ddx, rotations.x, scales.x),
            sampleDerivative(ddx, rotations.y, scales.y),
            sampleDerivative(ddx, rotations.z, scales.z),
        ]
        let ddyOut = [
            sampleDerivative(ddy, rotations.x, scales.x),
            sampleDerivative(ddy, rotations.y, scales.y),
            sampleDerivative(ddy, rotations.z, scales.z),
        ]
        return (coords, ddxOut, ddyOut, w1.vec3(w2, w3))
    }
}
