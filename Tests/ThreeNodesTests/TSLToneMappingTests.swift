import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL tone-mapping functions.
@MainActor
@Suite("TSLToneMapping")
struct TSLToneMappingTests {
    @Test("linearToneMapping multiplies by exposure and clamps")
    func linearMapping() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.5, 1.5, -0.2).linearToneMapping(ConstNode(float: 2))
            ),
            SIMD3<Float>(1, 1, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.25, 0.25, 0.25).linearToneMapping(ConstNode(float: 2))
            ),
            SIMD3<Float>(0.5, 0.5, 0.5),
            1e-5,
        )
    }

    @Test("reinhardToneMapping divides color by color plus one")
    func reinhardMapping() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(3, 3, 3).reinhardToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0.75, 0.75, 0.75),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).reinhardToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).reinhardToneMapping(ConstNode(float: 0))),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
    }

    @Test("cineonToneMapping matches the filmic curve")
    func cineonMapping() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.004, 0.004, 0.004).cineonToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).cineonToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.204, 0.204, 0.204).cineonToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(repeating: 0.254688),
            2e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).cineonToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(repeating: 0.683542),
            2e-4,
        )
    }

    @Test("acesFilmicToneMapping matches the ACES RRT and ODT fit")
    func acesFilmicMapping() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.18, 0.18, 0.18).acesFilmicToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(repeating: 0.213105),
            5e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).acesFilmicToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0, 0, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).acesFilmicToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(repeating: 0.763397),
            5e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.5, 0.8, 0.2).acesFilmicToneMapping(ConstNode(float: 0))
            ),
            SIMD3<Float>(0, 0, 0),
            1e-4,
        )
    }

    @Test("agxToneMapping matches the AgX algorithm")
    func agxMapping() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.18, 0.18, 0.18).agxToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(0.214549, 0.214502, 0.214499),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).agxToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0, 0, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).agxToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0.590229, 0.590136, 0.590102),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.5, 0.2, 0.1).agxToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(0.441477, 0.236864, 0.150757),
            1e-4,
        )
    }

    @Test("neutralToneMapping applies the flat desaturation offset")
    func neutralFlatOffset() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.1, 0.2, 0.3).neutralToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(0.06, 0.16, 0.26),
            1e-4,
        )
    }

    @Test("neutralToneMapping keeps black input at zero")
    func neutralBlack() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).neutralToneMapping(ConstNode(float: 1))),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
    }

    @Test("neutralToneMapping applies the quadratic desaturation offset")
    func neutralQuadraticOffset() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(0.05, 0.5, 0.5).neutralToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(0.015625, 0.465625, 0.465625),
            1e-4,
        )
    }

    @Test("neutralToneMapping compresses highlights")
    func neutralHighlights() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(1, 0.9, 0.5).neutralToneMapping(ConstNode(float: 1))
            ),
            SIMD3<Float>(0.869091, 0.779779, 0.422529),
            1e-4,
        )
    }
}
