import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL BSDF lighting and geometry-term calculations on the Swift TSL backends.
@MainActor
@Suite("TSLBSDFLighting")
struct TSLBSDFLightingTests {
    // MARK: - Vector helpers

    private func dot3(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> Float {
        a.x * b.x + a.y * b.y + a.z * b.z
    }

    private func cross3(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> SIMD3<Float> {
        SIMD3<Float>(
            a.y * b.z - a.z * b.y,
            a.z * b.x - a.x * b.z,
            a.x * b.y - a.y * b.x,
        )
    }

    private func sub3(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> SIMD3<Float> {
        SIMD3<Float>(a.x - b.x, a.y - b.y, a.z - b.z)
    }

    private func length3(_ value: SIMD3<Float>) -> Float {
        sqrt(dot3(value, value))
    }

    private func normalize3(_ value: SIMD3<Float>) -> SIMD3<Float> {
        value / length3(value)
    }

    private func edgeVectorFormFactor(
        _ v1: SIMD3<Float>,
        _ v2: SIMD3<Float>,
    ) -> SIMD3<Float> {
        let x = dot3(v1, v2)
        let y = abs(x)
        let a = (y * 0.0145206 + 0.4965155) * y + 0.8543985
        let b = (y + 4.1616724) * y + 3.4175940
        let v = a / b
        let thetaSinTheta = x > 0 ? v : 0.5 / sqrt(max(1 - x * x, 1e-7)) - v
        let c = cross3(v1, v2)
        return SIMD3<Float>(c.x * thetaSinTheta, c.y * thetaSinTheta, c.z * thetaSinTheta)
    }

    private func clippedSphereFormFactor(_ f: SIMD3<Float>) -> Float {
        let l = length3(f)
        return max((l * l + f.z) / (l + 1), 0)
    }

    private func vectorFormFactorSum(_ coords: [SIMD3<Float>]) -> SIMD3<Float> {
        var sum = SIMD3<Float>(0, 0, 0)
        for index in 0..<4 {
            let edge = edgeVectorFormFactor(coords[index], coords[(index + 1) % 4])
            sum = SIMD3<Float>(sum.x + edge.x, sum.y + edge.y, sum.z + edge.z)
        }
        return sum
    }

    private func vector3(_ v: (Float, Float, Float)) -> Node {
        Vector3Node(v.0, v.1, v.2)
    }

    private func simd3(_ v: (Float, Float, Float)) -> SIMD3<Float> {
        SIMD3<Float>(v.0, v.1, v.2)
    }

    private func attenuation(
        lightDistance: Float,
        cutoffDistance: Float,
        decayExponent: Float,
    ) -> Float {
        let falloff = 1 / max(pow(lightDistance, decayExponent), 0.01)
        if cutoffDistance <= 0 { return falloff }
        let window = min(max(1 - pow(lightDistance / cutoffDistance, 4), 0), 1)
        return falloff * window * window
    }

    // MARK: - directPointLight

    @Test("directPointLight combines normalized light vector and attenuated color")
    func directPointLightGeneral() throws {
        let color: (Float, Float, Float) = (1, 0.5, 0.25)
        let lightVector: (Float, Float, Float) = (3, 4, 0)
        let lightDistance: Float = sqrt(3 * 3 + 4 * 4)
        let cutoffDistance: Float = 10
        let decayExponent: Float = 2
        let atten = attenuation(
            lightDistance: lightDistance,
            cutoffDistance: cutoffDistance,
            decayExponent: decayExponent,
        )

        let result = vector3(color).directPointLight(
            lightVector: vector3(lightVector),
            cutoffDistance: ConstNode(float: cutoffDistance),
            decayExponent: ConstNode(float: decayExponent),
        )

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(result.lightDirection),
            SIMD3<Float>(0.6, 0.8, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Float>(color.0 * atten, color.1 * atten, color.2 * atten),
            1e-4,
        )
    }

    @Test("directPointLight without cutoff uses inverse-power falloff")
    func directPointLightNoCutoff() throws {
        let lightVector: (Float, Float, Float) = (0, 0, 5)
        let atten = 1 / max(pow(Float(5), Float(2)), 0.01)

        let result = Vector3Node(1, 1, 1).directPointLight(
            lightVector: vector3(lightVector),
            cutoffDistance: ConstNode(float: 0).toVar(),
            decayExponent: ConstNode(float: 2),
        )

        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result.lightDirection), SIMD3<Float>(0, 0, 1), 1e-5)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Float>(repeating: atten),
            1e-4,
        )
    }

    @Test("directPointLight beyond cutoff zeroes color and keeps normalized direction")
    func directPointLightBeyondCutoff() throws {
        let lightVector: (Float, Float, Float) = (0, 20, 0)

        let result = Vector3Node(1, 1, 1).directPointLight(
            lightVector: vector3(lightVector),
            cutoffDistance: ConstNode(float: 10),
            decayExponent: ConstNode(float: 2),
        )

        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result.lightDirection), SIMD3<Float>(0, 1, 0), 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result.lightColor), SIMD3<Float>(0, 0, 0), 1e-5)
    }

    @Test("directPointLight matches getDistanceAttenuation directly")
    func directPointLightCrossCheck() throws {
        let lightVector: (Float, Float, Float) = (6, 8, 0)
        let cutoffDistance: Float = 15
        let decayExponent: Float = 1.5

        let result = Vector3Node(1, 1, 1).directPointLight(
            lightVector: vector3(lightVector),
            cutoffDistance: ConstNode(float: cutoffDistance),
            decayExponent: ConstNode(float: decayExponent),
        )

        let atten = try TSLTestGPU.float(
            ConstNode(float: 10).getDistanceAttenuation(
                cutoffDistance: ConstNode(float: cutoffDistance),
                decayExponent: ConstNode(float: decayExponent),
            )
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(result.lightColor),
            SIMD3<Float>(repeating: atten),
            1e-5,
        )
    }

    // MARK: - LTC

    @Test("LTC_Uv matches the roughness and dotNV parameterization")
    func ltcUv() throws {
        let lutSize: Float = 64
        let lutScale = (lutSize - 1) / lutSize
        let lutBias = 0.5 / lutSize

        func expectedUv(dotNV: Float, roughness: Float) -> SIMD2<Float> {
            let clamped = min(max(dotNV, 0), 1)
            let u = roughness * lutScale + lutBias
            let v = sqrt(1 - clamped) * lutScale + lutBias
            return SIMD2(u, v)
        }

        let roughness: Float = 0.3
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector3Node(0, 0, 1).LTC_Uv(V: Vector3Node(0, 0.6, 0.8), roughness: ConstNode(float: roughness))
            ),
            expectedUv(dotNV: 0.8, roughness: roughness),
            1e-4,
        )

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector3Node(0, 0, 1).LTC_Uv(V: Vector3Node(0, 0, -1), roughness: ConstNode(float: roughness))
            ),
            expectedUv(dotNV: -1, roughness: roughness),
            1e-5,
        )
    }

    @Test("LTC_Evaluate_Volume matches the horizon-clipped form factor")
    func ltcEvaluateVolume() throws {
        let P: (Float, Float, Float) = (0, 0, 0)
        let p0: (Float, Float, Float) = (-1, -1, 1)
        let p1: (Float, Float, Float) = (-1, 1, 1)
        let p2: (Float, Float, Float) = (1, 1, 1)
        let p3: (Float, Float, Float) = (1, -1, 1)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) >= 0)

        let coords = [p0, p1, p2, p3].map {
            normalize3(sub3(simd3($0), simd3(P)))
        }
        let vff = vectorFormFactorSum(coords)
        let absVff = SIMD3<Float>(abs(vff.x), abs(vff.y), abs(vff.z))
        let expected = clippedSphereFormFactor(absVff)

        let result = vector3(P).LTC_Evaluate_Volume(p0: vector3(p0), p1: vector3(p1), p2: vector3(p2), p3: vector3(p3))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result), SIMD3<Float>(repeating: expected), 1e-4)
    }

    @Test("LTC_Evaluate_Volume is zero behind the light plane")
    func ltcEvaluateVolumeBackside() throws {
        let P: (Float, Float, Float) = (0, 0, 10)
        let p0: (Float, Float, Float) = (-1, -1, 1)
        let p1: (Float, Float, Float) = (-1, 1, 1)
        let p2: (Float, Float, Float) = (1, 1, 1)
        let p3: (Float, Float, Float) = (1, -1, 1)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) < 0)

        let result = vector3(P).LTC_Evaluate_Volume(p0: vector3(p0), p1: vector3(p1), p2: vector3(p2), p3: vector3(p3))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result), SIMD3<Float>(0, 0, 0), 1e-6)
    }

    @Test("LTC_Evaluate with identity mInv matches the T1/T2/N-frame form factor")
    func ltcEvaluateIdentity() throws {
        let N: (Float, Float, Float) = (0, 0, 1)
        let inverseSqrtTwo: Float = 1 / sqrt(2)
        let V: (Float, Float, Float) = (0, inverseSqrtTwo, inverseSqrtTwo)

        let dotVN = dot3(simd3(V), simd3(N))
        let nDotV = SIMD3<Float>(simd3(N).x * dotVN, simd3(N).y * dotVN, simd3(N).z * dotVN)
        let T1 = normalize3(sub3(simd3(V), nDotV))
        let T2raw = cross3(simd3(N), T1)
        let T2 = SIMD3<Float>(-T2raw.x, -T2raw.y, -T2raw.z)

        TSLTestSupportSupport.expectClose(T1.x, 0, 1e-6)
        TSLTestSupportSupport.expectClose(T1.y, 1, 1e-6)
        TSLTestSupportSupport.expectClose(T1.z, 0, 1e-6)
        TSLTestSupportSupport.expectClose(T2.x, 1, 1e-6)
        TSLTestSupportSupport.expectClose(T2.y, 0, 1e-6)
        TSLTestSupportSupport.expectClose(T2.z, 0, 1e-6)

        func toLocal(_ v: SIMD3<Float>) -> SIMD3<Float> {
            SIMD3<Float>(dot3(T1, v), dot3(T2, v), dot3(simd3(N), v))
        }

        let P: (Float, Float, Float) = (0, 0, 0)
        let p0: (Float, Float, Float) = (-1, -1, 2)
        let p1: (Float, Float, Float) = (-1, 1, 2)
        let p2: (Float, Float, Float) = (1, 1, 2)
        let p3: (Float, Float, Float) = (1, -1, 2)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) >= 0)

        let coords = [p0, p1, p2, p3].map {
            normalize3(toLocal(sub3(simd3($0), simd3(P))))
        }
        let expected = clippedSphereFormFactor(vectorFormFactorSum(coords))

        let result = vector3(N).LTC_Evaluate(
            V: vector3(V),
            P: vector3(P),
            mInv: Matrix3Node(Matrix3()),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result), SIMD3<Float>(repeating: expected), 1e-4)
    }

    @Test("LTC_Evaluate is zero behind the light plane")
    func ltcEvaluateBackside() throws {
        let N: (Float, Float, Float) = (0, 0, 1)
        let inverseSqrtTwo: Float = 1 / sqrt(2)
        let V: (Float, Float, Float) = (0, inverseSqrtTwo, inverseSqrtTwo)
        let P: (Float, Float, Float) = (0, 0, 10)
        let p0: (Float, Float, Float) = (-1, -1, 2)
        let p1: (Float, Float, Float) = (-1, 1, 2)
        let p2: (Float, Float, Float) = (1, 1, 2)
        let p3: (Float, Float, Float) = (1, -1, 2)

        let lightNormal = cross3(sub3(simd3(p1), simd3(p0)), sub3(simd3(p3), simd3(p0)))
        #expect(dot3(lightNormal, sub3(simd3(P), simd3(p0))) < 0)

        let result = vector3(N).LTC_Evaluate(
            V: vector3(V),
            P: vector3(P),
            mInv: Matrix3Node(Matrix3()),
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result), SIMD3<Float>(0, 0, 0), 1e-6)
    }

    @Test("LTC_Evaluate and LTC_Evaluate_Volume work in the same shader")
    func ltcEvaluateCombined() throws {
        let P: (Float, Float, Float) = (0, 0, 0)
        let p0: (Float, Float, Float) = (-1, -1, 1)
        let p1: (Float, Float, Float) = (-1, 1, 1)
        let p2: (Float, Float, Float) = (1, 1, 1)
        let p3: (Float, Float, Float) = (1, -1, 1)

        let coordsVolume = [p0, p1, p2, p3].map {
            normalize3(sub3(simd3($0), simd3(P)))
        }
        let vffVolume = vectorFormFactorSum(coordsVolume)
        let expectedVolume = clippedSphereFormFactor(
            SIMD3<Float>(abs(vffVolume.x), abs(vffVolume.y), abs(vffVolume.z))
        )

        let N: (Float, Float, Float) = (0, 0, 1)
        let inverseSqrtTwo: Float = 1 / sqrt(2)
        let V: (Float, Float, Float) = (0, inverseSqrtTwo, inverseSqrtTwo)
        let p0e: (Float, Float, Float) = (-1, -1, 2)
        let p1e: (Float, Float, Float) = (-1, 1, 2)
        let p2e: (Float, Float, Float) = (1, 1, 2)
        let p3e: (Float, Float, Float) = (1, -1, 2)

        func toLocal(_ v: SIMD3<Float>) -> SIMD3<Float> {
            SIMD3<Float>(v.y, v.x, v.z)
        }

        let coordsEvaluate = [p0e, p1e, p2e, p3e].map {
            normalize3(toLocal(sub3(simd3($0), simd3(P))))
        }
        let expectedEvaluate = clippedSphereFormFactor(vectorFormFactorSum(coordsEvaluate))

        let volumeResult = vector3(P).LTC_Evaluate_Volume(
            p0: vector3(p0),
            p1: vector3(p1),
            p2: vector3(p2),
            p3: vector3(p3),
        )
        let evaluateResult = vector3(N).LTC_Evaluate(
            V: vector3(V),
            P: vector3(P),
            mInv: Matrix3Node(Matrix3()),
            p0: vector3(p0e),
            p1: vector3(p1e),
            p2: vector3(p2e),
            p3: vector3(p3e),
        )

        let combined = volumeResult.x.vec4(evaluateResult.x, volumeResult.y, evaluateResult.y)
        let evaluation = try TSLTestGPU.evaluate(combined)
        TSLTestSupportSupport.expectClose(evaluation.x, expectedVolume, 1e-4)
        TSLTestSupportSupport.expectClose(evaluation.y, expectedEvaluate, 1e-4)
        TSLTestSupportSupport.expectClose(evaluation.z, expectedVolume, 1e-4)
        TSLTestSupportSupport.expectClose(evaluation.w, expectedEvaluate, 1e-4)
    }
}
