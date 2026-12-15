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

    @objc(TSWVTKLoader)
    public final class TSWVTKLoader: NSObject {
        private let loader = VTKLoader()
        @objc public override init() { super.init() }
        @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGeometry {
            TSWGeometry(geometry: try loader.parse(data))
        }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWGeometry) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            loader.load(
                url,
                { geometry in onLoad(TSWGeometry(geometry: geometry)) },
                nil,
                { error in onError(error as NSError) },
            )
        }
    }
#endif
