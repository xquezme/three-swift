import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL irradiance calculations.
@MainActor
@Suite("TSLIrradiance")
struct TSLIrradianceTests {
    private let shValues: [[Float]] = [
        [1, 0, 0], [0, 1, 0], [0, 0, 1],
        [0.5, 0.5, 0], [0.2, 0, 0.3], [0, 0.4, 0],
        [0.1, 0.1, 0.1], [0, 0, 0.6], [0.3, 0, 0],
    ]

    private func makeShArray(_ values: [[Float]]) -> ArrayNode {
        let nodes: [Node] = values.map { Vector3Node($0[0], $0[1], $0[2]) }
        return ArrayNode(nodes)
    }

    @Test("getShIrradianceAt matches SphericalHarmonics3 for several normals")
    func irradianceValues() throws {
        let shArray = makeShArray(shValues)
        var sh = SphericalHarmonics3()
        _ = sh.set(shValues.map { Vector3($0[0], $0[1], $0[2]) })

        let inverseSqrt3 = Float(1) / Float(3).squareRoot()
        let cases: [[Float]] = [
            [0, 0, 1],
            [1, 0, 0],
            [inverseSqrt3, inverseSqrt3, inverseSqrt3],
        ]

        for normal in cases {
            var target = Vector3()
            let expected = sh.getIrradianceAt(Vector3(normal[0], normal[1], normal[2]), &target)
            TSLTestSupportSupport.expectClose(
                try TSLTestGPU.vector3(
                    Vector3Node(normal[0], normal[1], normal[2]).getShIrradianceAt(shArray)
                ),
                SIMD3<Float>(expected.x, expected.y, expected.z),
                1e-4,
            )
        }
    }

    @Test("getShIrradianceAt is zero for all-zero SH coefficients")
    func irradianceZeroValues() throws {
        let shArray = makeShArray(Array(repeating: [Float(0), 0, 0], count: 9))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 1, 0).getShIrradianceAt(shArray)),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.6, 0, 0.8).getShIrradianceAt(shArray)),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
    }
}
