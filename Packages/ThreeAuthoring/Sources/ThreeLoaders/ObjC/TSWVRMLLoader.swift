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

    @objc(TSWVRMLLoader)
    public final class TSWVRMLLoader: NSObject {
        private let loader = VRMLLoader()
        @objc public override init() { super.init() }
        @objc(parseText:error:) public func parseText(_ text: String) throws -> TSWGroup {
            TSWGroup(group: try loader.parse(text))
        }
        @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup {
            TSWGroup(group: try loader.parse(data))
        }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
            loader.load(url, { group in onLoad(TSWGroup(group: group)) }, nil, { error in onError(error as NSError) })
        }
    }
#endif
