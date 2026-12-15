#if THREE_SWIFT_OBJC
    import Foundation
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

    @objc(TSWMaterialXArchive)
    public final class TSWMaterialXArchive: NSObject {
        let value: MaterialXArchive
        init(value: MaterialXArchive) {
            self.value = value
            super.init()
        }
        @objc public var text: String { value.text }
        @objc public var mtlxPath: String { value.mtlxPath }
        @objc public var fileCount: Int { value.files.count }
    }

    @objc(TSWMaterialXArchiveResolver)
    public final class TSWMaterialXArchiveResolver: NSObject {
        private let value: MaterialXArchiveResolver
        init(value: MaterialXArchiveResolver) {
            self.value = value
            super.init()
        }
        @objc(resolveURI:) public func resolve(_ uri: String) -> Data? { value.resolve(uri) }
        @objc public func dispose() { value.dispose() }
    }

    @objc(TSWMaterialXArchiveUtilities)
    public final class TSWMaterialXArchiveUtilities: NSObject {
        @objc public static func isZipBuffer(_ data: Data) -> Bool { data.isZipBuffer() }
        @objc(readMtlxArchiveData:error:) public static func readMtlxArchive(_ data: Data) throws -> TSWMaterialXArchive
        {
            TSWMaterialXArchive(value: try data.readMtlxArchive())
        }
        @objc(createArchiveResolverWithFiles:) public static func createArchiveResolver(
            _ files: [String: Data]
        ) -> TSWMaterialXArchiveResolver {
            TSWMaterialXArchiveResolver(value: MaterialXArchiveResolver(files: files))
        }
    }
#endif
