#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeCodecs
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWZstd)
    public final class TSWZstd: NSObject {
        @objc(decompressData:error:) public static func decompress(_ data: Data) throws -> Data {
            try Zstd.decompress(data)
        }
        @objc(decompressData:expectedSize:error:) public static func decompress(
            _ data: Data,
            expectedSize: Int,
        ) throws -> Data {
            try Zstd.decompress(data, expectedSize: expectedSize)
        }
    }
#endif
