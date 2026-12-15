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

    @objc(TSWTerrainGenerator)
    public final class TSWTerrainGenerator: NSObject {
        let value = TerrainGenerator()
        public override init() { super.init() }
        @objc public var seed: Float {
            get { value.parameters.seed }
            set { value.setSeed(newValue) }
        }
        @objc public var size: Float {
            get { value.parameters.size }
            set { value.setSize(newValue) }
        }
        @objc public var segments: Int {
            get { value.parameters.segments }
            set { value.setSegments(newValue) }
        }
        @objc public var heightScale: Float {
            get { value.parameters.heightScale }
            set { value.setHeightScale(newValue) }
        }
        @objc public var octaves: Int {
            get { value.parameters.octaves }
            set { value.setOctaves(newValue) }
        }
        @objc public var talusPasses: Int {
            get { value.parameters.talusPasses }
            set { value.setTalusPasses(newValue) }
        }
        @objc public var minY: Float { value.minY }
        @objc public var maxY: Float { value.maxY }
        @objc public func build() -> TSWGroup { TSWGroup(group: value.build()) }
        @objc(sampleHeightX:z:) public func sampleHeight(_ x: Float, _ z: Float) -> Float {
            value.sampleHeight(x, z)
        }
        @objc(sampleSlopeX:z:) public func sampleSlope(_ x: Float, _ z: Float) -> Float { value.sampleSlope(x, z) }
        @objc public func dispose() { value.dispose() }
    }
#endif
