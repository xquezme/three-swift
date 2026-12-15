#if THREE_SWIFT_OBJC
    import CoreGraphics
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

    @objc(TSWTileCreasedNormalsPlugin)
    @MainActor
    public final class TSWTileCreasedNormalsPlugin: NSObject {
        private let plugin: TileCreasedNormalsPlugin

        public override init() {
            plugin = TileCreasedNormalsPlugin()
            super.init()
        }

        @objc(initWithCreaseAngle:)
        public init(creaseAngle: Float) {
            plugin = TileCreasedNormalsPlugin(creaseAngle: creaseAngle)
            super.init()
        }

        @objc public var creaseAngle: Float {
            get { plugin.creaseAngle }
            set { plugin.creaseAngle = newValue }
        }

        @objc(processTileModel:completion:)
        public func processTileModel(_ scene: TSWObject3D, completion: @escaping () -> Void) {
            Task { @MainActor in
                await plugin.processTileModel(scene.object)
                completion()
            }
        }

        @objc public func dispose() {
            plugin.dispose()
        }
    }
#endif
