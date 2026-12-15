import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL BRDF terms and edge cases on the Swift TSL backends.
@MainActor
@Suite("TSLBRDF")
struct TSLBRDFTests {
    // MARK: - Reference formulas

    private func ggxD(alpha: Float, dotNH: Float) -> Float {
        let a2 = alpha * alpha
        let denom = 1 - dotNH * dotNH * (1 - a2)
        return a2 / (denom * denom) / Float.pi
    }

    private func epicFresnel(f0: Float, f90: Float, dotVH: Float) -> Float {
        let fresnel = Float(pow(2.0, Double(dotVH * (-5.55473 * dotVH - 6.98316))))
        return f0 * (1 - fresnel) + f90 * fresnel
    }

    private func eon(
        rho: Float,
        roughness: Float,
        dotNV: Float,
        dotNL: Float,
        dotVL: Float,
    ) -> Float {
        let a = 1 / (1 + (0.5 - 2 / (3 * Float.pi)) * roughness)
        let s = dotVL - dotNV * dotNL
        let sOverT = s > 0 ? s / max(dotNV, dotNL, 1e-7) : s
        let singleScatter = rho / Float.pi * a * (1 + roughness * sOverT)

        func directionalAlbedo(_ mu: Float) -> Float {
            let muComp = 1 - mu
            let gOverPi =
                muComp * (0.0571085289 + muComp * (0.491881867 + muComp * (-0.332181442 + muComp * 0.0714429953)))
            return a * (1 + roughness * gOverPi)
        }

        let averageAlbedo = a * (1 + (2.0 / 3.0 - 28.0 / (15.0 * Float.pi)) * roughness)
        let rhoMultiScatter = rho * rho * averageAlbedo / max(1e-7, 1 - rho * (1 - averageAlbedo))
        let multiScatter =
            rhoMultiScatter / Float.pi
            * max(1e-7, 1 - directionalAlbedo(dotNV))
            * max(1e-7, 1 - directionalAlbedo(dotNL))
            / max(1e-7, 1 - averageAlbedo)

        return singleScatter + multiScatter
    }

    private func eonDirectionalAlbedo(
        rho: Float,
        roughness: Float,
        dotNV: Float,
    ) -> Float {
        let a = 1 / (1 + (0.5 - 2 / (3 * Float.pi)) * roughness)
        let muComp = 1 - dotNV
        let gOverPi = muComp * (0.0571085289 + muComp * (0.491881867 + muComp * (-0.332181442 + muComp * 0.0714429953)))
        let fonAlbedo = a * (1 + roughness * gOverPi)
        let averageAlbedo = a * (1 + (2.0 / 3.0 - 28.0 / (15.0 * Float.pi)) * roughness)
        let rhoMultiScatter = rho * rho * averageAlbedo / max(1e-7, 1 - rho * (1 - averageAlbedo))
        return rho * fonAlbedo + rhoMultiScatter * (1 - fonAlbedo)
    }

    // MARK: - Normal distribution and Fresnel

    @Test("D_GGX matches the normal distribution function formula")
    func dGGX() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).D_GGX(dotNH: ConstNode(float: 0.9))),
            ggxD(alpha: 0.5, dotNH: 0.9),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.2).D_GGX(dotNH: ConstNode(float: 0.3))),
            ggxD(alpha: 0.2, dotNH: 0.3),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).D_GGX(dotNH: ConstNode(float: 1))),
            1 / (Float.pi * 0.25),
            1e-4,
        )
    }

    @Test("D_GGX_Anisotropic reduces to D_GGX in the isotropic on-axis case")
    func dGGXAnisotropic() throws {
        let alpha: Float = 0.4
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: alpha).D_GGX_Anisotropic(
                    alphaB: ConstNode(float: alpha),
                    dotNH: ConstNode(float: 1),
                    dotTH: ConstNode(float: 0),
                    dotBH: ConstNode(float: 0),
                )
            ),
            1 / (Float.pi * alpha * alpha),
            1e-4,
        )

        let alphaT: Float = 0.3
        let alphaB: Float = 0.6
        let dotNH: Float = 0.8
        let dotTH: Float = 0.2
        let dotBH: Float = 0.1
        let a2 = alphaT * alphaB
        let v = SIMD3<Float>(alphaB * dotTH, alphaT * dotBH, a2 * dotNH)
        let v2 = v.x * v.x + v.y * v.y + v.z * v.z
        let w2 = a2 / v2
        let expected = (1 / Float.pi) * a2 * w2 * w2

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: alphaT).D_GGX_Anisotropic(
                    alphaB: ConstNode(float: alphaB),
                    dotNH: ConstNode(float: dotNH),
                    dotTH: ConstNode(float: dotTH),
                    dotBH: ConstNode(float: dotBH),
                )
            ),
            expected,
            1e-4,
        )
    }

    @Test("F_Schlick reduces to f0 at normal incidence and f90 at grazing incidence")
    func fSchlick() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 0.04).F_Schlick(f90: ConstNode(float: 1), dotVH: ConstNode(float: 0))
            ),
            1,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 0.04).F_Schlick(f90: ConstNode(float: 1), dotVH: ConstNode(float: 1))
            ),
            0.04,
            1e-3,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 0.04).F_Schlick(f90: ConstNode(float: 1), dotVH: ConstNode(float: 0.6))
            ),
            epicFresnel(f0: 0.04, f90: 1, dotVH: 0.6),
            1e-4,
        )
    }

    @Test("Schlick_to_F0 matches the classic Schlick inversion formula")
    func schlickToF0() throws {
        let dotVH: Float = 0.7
        let f90: Float = 1
        let x = min(max(1 - dotVH, 0), 1)
        let x5 = min(max(pow(x, 5), 0), 0.9999)
        let f: Float = 0.5
        let expected = (f - f90 * x5) / (1 - x5)

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(f, f, f).Schlick_to_F0(f90: ConstNode(float: f90), dotVH: ConstNode(float: dotVH))
            ),
            SIMD3<Float>(repeating: expected),
            1e-4,
        )

        let f0: Float = 0.08
        let fFromSchlick = f0 * (1 - x5) + f90 * x5
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(fFromSchlick, fFromSchlick, fFromSchlick).Schlick_to_F0(
                    f90: ConstNode(float: f90),
                    dotVH: ConstNode(float: dotVH),
                )
            ),
            SIMD3<Float>(repeating: f0),
            1e-4,
        )
    }

    // MARK: - Visibility

    @Test("V_GGX_SmithCorrelated matches the Smith-correlated visibility formula")
    func vGGXSmithCorrelated() throws {
        let alpha: Float = 0.5
        let dotNL: Float = 0.8
        let dotNV: Float = 0.6
        let a2 = alpha * alpha
        let gv = dotNL * sqrt(a2 + (1 - a2) * dotNV * dotNV)
        let gl = dotNV * sqrt(a2 + (1 - a2) * dotNL * dotNL)
        let expected = 0.5 / max(gv + gl, 1e-6)

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: alpha).V_GGX_SmithCorrelated(
                    dotNL: ConstNode(float: dotNL),
                    dotNV: ConstNode(float: dotNV),
                )
            ),
            expected,
            1e-4,
        )
    }

    @Test("V_GGX_SmithCorrelated_Anisotropic matches its documented formula")
    func vGGXSmithCorrelatedAnisotropic() throws {
        let alphaT: Float = 0.3
        let alphaB: Float = 0.6
        let dotTV: Float = 0.2
        let dotBV: Float = 0.4
        let dotTL: Float = 0.1
        let dotBL: Float = 0.3
        let dotNV: Float = 0.5
        let dotNL: Float = 0.7

        func length3(_ x: Float, _ y: Float, _ z: Float) -> Float {
            sqrt(x * x + y * y + z * z)
        }

        let gv = dotNL * length3(alphaT * dotTV, alphaB * dotBV, dotNV)
        let gl = dotNV * length3(alphaT * dotTL, alphaB * dotBL, dotNL)
        let expected = 0.5 / max(gv + gl, 1e-6)

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: alphaT).V_GGX_SmithCorrelated_Anisotropic(
                    alphaB: ConstNode(float: alphaB),
                    dotTV: ConstNode(float: dotTV),
                    dotBV: ConstNode(float: dotBV),
                    dotTL: ConstNode(float: dotTL),
                    dotBL: ConstNode(float: dotBL),
                    dotNV: ConstNode(float: dotNV),
                    dotNL: ConstNode(float: dotNL),
                )
            ),
            expected,
            1e-4,
        )
    }

    // MARK: - Diffuse BRDF

    @Test("BRDF_Lambert is diffuseColor / PI")
    func brdfLambert() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.8, 0.4, 0.2).BRDF_Lambert()),
            SIMD3<Float>(0.8 / Float.pi, 0.4 / Float.pi, 0.2 / Float.pi),
            1e-5,
        )
    }

    @Test("BRDF_EON matches the energy-preserving rough diffuse model")
    func brdfEON() throws {
        let normal = Vector3Node(0, 0, 1)
        let viewDirection = Vector3Node(0.6, 0, 0.8)
        let lightDirection = Vector3Node(0.6, 0, 0.8)
        let diffuseColor: [Float] = [0.8, 0.4, 0.2]
        let roughness: Float = 0.7
        let expected = diffuseColor.map {
            eon(rho: $0, roughness: roughness, dotNV: 0.8, dotNL: 0.8, dotVL: 1.0)
        }

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                lightDirection.BRDF_EON(
                    diffuseColor: Vector3Node(diffuseColor[0], diffuseColor[1], diffuseColor[2]),
                    roughness: ConstNode(float: roughness),
                    normalView: normal,
                    viewDirection: viewDirection,
                )
            ),
            SIMD3<Float>(expected[0], expected[1], expected[2]),
            1e-4,
        )

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                lightDirection.BRDF_EON(
                    diffuseColor: Vector3Node(diffuseColor[0], diffuseColor[1], diffuseColor[2]),
                    roughness: ConstNode(float: 0),
                    normalView: normal,
                    viewDirection: viewDirection,
                )
            ),
            SIMD3<Float>(diffuseColor[0] / Float.pi, diffuseColor[1] / Float.pi, diffuseColor[2] / Float.pi),
            1e-5,
        )
    }

    @Test("EON_DirectionalAlbedo preserves energy in a white furnace")
    func eonDirectionalAlbedo() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(1, 1, 1).EON_DirectionalAlbedo(
                    roughness: ConstNode(float: 0.9),
                    dotNV: ConstNode(float: 0.2),
                )
            ),
            SIMD3<Float>(1, 1, 1),
            1e-5,
        )

        let diffuseColor: [Float] = [0.8, 0.4, 0.2]
        let expected = diffuseColor.map {
            eonDirectionalAlbedo(rho: $0, roughness: 0.7, dotNV: 0.3)
        }
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(diffuseColor[0], diffuseColor[1], diffuseColor[2]).EON_DirectionalAlbedo(
                    roughness: ConstNode(float: 0.7),
                    dotNV: ConstNode(float: 0.3),
                )
            ),
            SIMD3<Float>(expected[0], expected[1], expected[2]),
            1e-5,
        )
    }

    // MARK: - Specular BRDF

    @Test("BRDF_GGX composes F_Schlick, V_GGX_SmithCorrelated, and D_GGX")
    func brdfGGX() throws {
        let normal = Vector3Node(0, 0, 1)
        let viewDirection = Vector3Node(0, 0, 1)
        let lightDirection = Vector3Node(0, 0.6, 0.8)
        let roughness: Float = 0.5
        let f0: Float = 0.04
        let f90: Float = 1

        let halfDir: SIMD3<Float> = [0, 0.6, 1.8]
        let halfLen = sqrt(halfDir.x * halfDir.x + halfDir.y * halfDir.y + halfDir.z * halfDir.z)
        let h = halfDir / halfLen

        let dotNL: Float = min(max(0.8, 0), 1)
        let dotNV: Float = min(max(1, 0), 1)
        let dotNH: Float = min(max(h.z, 0), 1)
        let dotVH: Float = min(max(h.z, 0), 1)

        let alpha = roughness * roughness
        let F = epicFresnel(f0: f0, f90: f90, dotVH: dotVH)

        let a2 = alpha * alpha
        let oneMinusA2 = 1 - a2
        let gv = dotNL * sqrt(a2 + oneMinusA2 * dotNV * dotNV)
        let gl = dotNV * sqrt(a2 + oneMinusA2 * dotNL * dotNL)
        let V: Float = 0.5 / max(gv + gl, 1e-6)
        let D = ggxD(alpha: alpha, dotNH: dotNH)
        let expected = F * V * D

        let result = lightDirection.BRDF_GGX(
            f0: ConstNode(float: f0),
            f90: ConstNode(float: f90),
            roughness: ConstNode(float: roughness),
            normalView: normal,
            viewDirection: viewDirection,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(result), expected, 1e-3)
    }

    // MARK: - Distance attenuation

    @Test("getDistanceAttenuation without a cutoff is inverse-power falloff")
    func distanceAttenuationNoCutoff() throws {
        let lightDistance: Float = 4
        let decayExponent: Float = 2
        let expected = 1 / max(pow(lightDistance, decayExponent), 0.01)

        let result = ConstNode(float: lightDistance).getDistanceAttenuation(
            cutoffDistance: ConstNode(float: 0).toVar(),
            decayExponent: ConstNode(float: decayExponent),
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(result), expected, 1e-4)
    }

    @Test("getDistanceAttenuation with a cutoff applies the smooth window")
    func distanceAttenuationWithCutoff() throws {
        let lightDistance: Float = 4
        let decayExponent: Float = 2
        let cutoffDistance: Float = 10
        let falloff = 1 / max(pow(lightDistance, decayExponent), 0.01)
        let window = min(max(1 - pow(lightDistance / cutoffDistance, 4), 0), 1)
        let expected = falloff * window * window

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: lightDistance).getDistanceAttenuation(
                    cutoffDistance: ConstNode(float: cutoffDistance),
                    decayExponent: ConstNode(float: decayExponent),
                )
            ),
            expected,
            1e-4,
        )

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 20).getDistanceAttenuation(
                    cutoffDistance: ConstNode(float: cutoffDistance),
                    decayExponent: ConstNode(float: decayExponent),
                )
            ),
            0,
            1e-5,
        )
    }
}
