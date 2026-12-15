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

    @objc(TSWNRRDLoader)
    public final class TSWNRRDLoader: NSObject {
        private let loader = NRRDLoader()
        @objc public override init() { super.init() }
        @objc public var segmentation: Bool {
            get { loader.segmentation }
            set { loader.setSegmentation(newValue) }
        }
        @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWVolume {
            TSWVolume(wrapping: try loader.parse(data))
        }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(_ url: String, onLoad: @escaping (TSWVolume) -> Void, onError: @escaping (NSError) -> Void)
        {
            loader.load(
                url,
                { volume in
                    onLoad(TSWVolume(wrapping: volume))
                },
                nil,
                { error in onError(error as NSError) },
            )
        }
    }
#endif
