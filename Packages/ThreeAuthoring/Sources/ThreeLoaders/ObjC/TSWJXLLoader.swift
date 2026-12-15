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

    @objc(TSWJXLLoader)
    @MainActor
    public final class TSWJXLLoader: NSObject {
        private let loader = JXLLoader()
        @objc public override init() { super.init() }
        @objc public func parseData(_ data: Data) throws -> TSWDataTexture {
            TSWDataTexture(texture: try loader.parse(data))
        }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWDataTexture) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let texture: DataTexture = try await loader.loadAsync(url)
                    onLoad(TSWDataTexture(texture: texture))
                } catch {
                    onError(error as NSError)
                }
            }
        }
    }
#endif
