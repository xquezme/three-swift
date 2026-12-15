#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeHelpers
    import ThreeAnimation
    import ThreeAudio
    import ThreeControls
    import ThreeCurves
    import ThreeNodes
    import ThreeRenderMetal
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWSimplifyModifier)
    @MainActor
    public final class TSWSimplifyModifier: NSObject {
        private let modifier = SimplifyModifier()
        @objc public override init() { super.init() }
        @objc(modifyGeometry:count:completion:)
        public func modify(_ geometry: TSWGeometry, count: Int, completion: @escaping (TSWGeometry?, NSError?) -> Void)
        {
            Task { @MainActor in
                do {
                    completion(TSWGeometry(geometry: try await modifier.modify(geometry.geometry, count)), nil)
                } catch {
                    completion(nil, error as NSError)
                }
            }
        }
    }
#endif
