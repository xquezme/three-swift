import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath
extension Node {
    /// Applies linear tone mapping with exposure.
    ///
    /// ```js
    /// const color = linearToneMapping( vec3( 0.25 ), float( 2 ) );
    /// ```
    ///
    /// ```swift
    /// let color = linearToneMapping(vec3(0.25, 0.25, 0.25), float(2))
    /// ```
    public func linearToneMapping(_ exposure: Node) -> Node {
        let c = self.vec3()
        return c.mul(exposure).clamp(0.0, 1.0)
    }
}
extension Node {
    /// Applies Reinhard tone mapping with exposure.
    ///
    /// ```js
    /// const color = reinhardToneMapping( vec3( 3 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let color = reinhardToneMapping(vec3(3, 3, 3), float(1))
    /// ```
    public func reinhardToneMapping(_ exposure: Node) -> Node {
        let c = self.vec3().mul(exposure)
        return c.div(c.add(1.0)).clamp(0.0, 1.0)
    }
}
extension Node {
    /// Applies Cineon tone mapping with exposure.
    ///
    /// ```js
    /// const color = cineonToneMapping( vec3( 0.204 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let color = cineonToneMapping(vec3(0.204, 0.204, 0.204), float(1))
    /// ```
    public func cineonToneMapping(_ exposure: Node) -> Node {
        let c = self.vec3().mul(exposure).sub(0.004).max(0.0)
        let a = c.mul(c.mul(6.2).add(0.5))
        let b = c.mul(c.mul(6.2).add(1.7)).add(0.06)
        return a.div(b).pow(2.2)
    }
}
extension Node {
    /// Applies ACES filmic tone mapping with exposure.
    ///
    /// ```js
    /// const color = acesFilmicToneMapping( vec3( 0.18 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let color = acesFilmicToneMapping(vec3(0.18, 0.18, 0.18), float(1))
    /// ```
    public func acesFilmicToneMapping(_ exposure: Node) -> Node {
        let inputMatrix = Matrix3Node(
            TSLToneMappingNodesPrivateSupport.toneMappingMatrix3(
                (0.59719, 0.35458, 0.04823),
                (0.07600, 0.90834, 0.01566),
                (0.02840, 0.13383, 0.83777),
            )
        )
        let outputMatrix = Matrix3Node(
            TSLToneMappingNodesPrivateSupport.toneMappingMatrix3(
                (1.60475, -0.53108, -0.07367),
                (-0.10208, 1.10813, -0.00605),
                (-0.00327, -0.07276, 1.07602),
            )
        )

        var result = self.vec3().mul(exposure).div(0.6)
        result = inputMatrix.mul(result)
        result = (result).rrtAndODTFit()
        result = outputMatrix.mul(result)
        return result.clamp(0.0, 1.0)
    }
}

extension Node {
    fileprivate func rrtAndODTFit() -> Node {
        let a = self.mul(self.add(0.0245786)).sub(0.000090537)
        let b = self.mul(self.mul(0.983729).add(0.4329510)).add(0.238081)
        return a.div(b)
    }
}
extension Node {
    /// Applies AgX tone mapping with exposure.
    ///
    /// ```js
    /// const color = agxToneMapping( vec3( 0.18 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let color = agxToneMapping(vec3(0.18, 0.18, 0.18), float(1))
    /// ```
    public func agxToneMapping(_ exposure: Node) -> Node {
        let linearRec2020ToLinearSRGB = Matrix3Node(
            TSLToneMappingNodesPrivateSupport.toneMappingMatrix3(
                columns: (1.6605, -0.1246, -0.0182),
                (-0.5876, 1.1329, -0.1006),
                (-0.0728, -0.0083, 1.1187),
            )
        )
        let linearSRGBToLinearRec2020 = Matrix3Node(
            TSLToneMappingNodesPrivateSupport.toneMappingMatrix3(
                columns: (0.6274, 0.0691, 0.0164),
                (0.3293, 0.9195, 0.0880),
                (0.0433, 0.0113, 0.8956),
            )
        )
        let agxInsetMatrix = Matrix3Node(
            TSLToneMappingNodesPrivateSupport.toneMappingMatrix3(
                columns: (0.856627153315983, 0.137318972929847, 0.11189821299995),
                (0.0951212405381588, 0.761241990602591, 0.0767994186031903),
                (0.0482516061458583, 0.101439036467562, 0.811302368396859),
            )
        )
        let agxOutsetMatrix = Matrix3Node(
            TSLToneMappingNodesPrivateSupport.toneMappingMatrix3(
                columns: (1.1271005818144368, -0.1413297634984383, -0.14132976349843826),
                (-0.11060664309660323, 1.157823702216272, -0.11060664309660294),
                (-0.016493938717834573, -0.016493938717834257, 1.2519364065950405),
            )
        )
        let agxMinEv = ConstNode(float: -12.47393)
        let agxMaxEv = ConstNode(float: 4.026069)

        var result = self.vec3().mul(exposure)
        result = linearSRGBToLinearRec2020.mul(result)
        result = agxInsetMatrix.mul(result)
        result = result.max(1e-10)
        result = result.log2()
        result = result.sub(agxMinEv).div(agxMaxEv.sub(agxMinEv))
        result = result.clamp(0.0, 1.0)
        result = (result).agxDefaultContrastApprox()
        result = agxOutsetMatrix.mul(result)
        result = result.max(0.0).pow(Vector3Node(2.2, 2.2, 2.2))
        result = linearRec2020ToLinearSRGB.mul(result)
        return result.clamp(0.0, 1.0)
    }
}

extension Node {
    fileprivate func agxDefaultContrastApprox() -> Node {
        let x2 = self.mul(self)
        let x4 = x2.mul(x2)
        let term1 = ConstNode(float: 15.5).mul(x4.mul(x2))
        let term2 = ConstNode(float: 40.14).mul(x4.mul(self))
        let term3 = ConstNode(float: 31.96).mul(x4)
        let term4 = ConstNode(float: 6.868).mul(x2.mul(self))
        let term5 = ConstNode(float: 0.4298).mul(x2)
        let term6 = ConstNode(float: 0.1191).mul(self)
        return term1.sub(term2).add(term3.sub(term4).add(term5.add(term6.sub(0.00232))))
    }
}
extension Node {
    /// Applies neutral tone mapping with exposure.
    ///
    /// ```js
    /// const color = neutralToneMapping( vec3( 0.1, 0.2, 0.3 ), float( 1 ) );
    /// ```
    ///
    /// ```swift
    /// let color = neutralToneMapping(vec3(0.1, 0.2, 0.3), float(1))
    /// ```
    public func neutralToneMapping(_ exposure: Node) -> Node {
        let startCompression = ConstNode(float: 0.8 - 0.04)
        let desaturation = ConstNode(float: 0.15)

        let c = self.vec3().mul(exposure)
        let x = c.r.min(c.g.min(c.b))
        let offset = x.lessThan(0.08).select(x.sub(ConstNode(float: 6.25).mul(x.mul(x))), ConstNode(float: 0.04))
        let offsetColor = c.sub(offset)
        let peak = offsetColor.r.max(offsetColor.g.max(offsetColor.b))

        let d = ConstNode(float: 1).sub(startCompression)
        let newPeak = d.mul(d).div(peak.add(d.sub(startCompression))).oneMinus()
        let compressed = offsetColor.mul(newPeak.div(peak))
        let g = ConstNode(float: 1).div(desaturation.mul(peak.sub(newPeak)).add(1.0)).oneMinus()
        let mixed = compressed.mix(newPeak.vec3(), g)

        return peak.lessThan(startCompression).select(offsetColor, mixed)
    }
}

private enum TSLToneMappingNodesPrivateSupport: Sendable {
    fileprivate static func toneMappingMatrix3(
        columns c0: (Float, Float, Float),
        _ c1: (Float, Float, Float),
        _ c2: (Float, Float, Float),
    ) -> Matrix3 {
        var matrix = Matrix3()
        matrix.elements = [
            c0.0, c0.1, c0.2,
            c1.0, c1.1, c1.2,
            c2.0, c2.1, c2.2,
        ]
        return matrix
    }
    fileprivate static func toneMappingMatrix3(
        _ r0: (Float, Float, Float),
        _ r1: (Float, Float, Float),
        _ r2: (Float, Float, Float),
    ) -> Matrix3 {
        Matrix3(
            r0.0,
            r0.1,
            r0.2,
            r1.0,
            r1.1,
            r1.2,
            r2.0,
            r2.1,
            r2.2,
        )
    }
}
