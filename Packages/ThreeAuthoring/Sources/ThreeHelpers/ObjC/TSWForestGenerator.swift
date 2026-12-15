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

    @objc(TSWForestGeneratorOptions)
    public final class TSWForestGeneratorOptions: NSObject {
        var value = ForestGenerator.Options()
        public override init() { super.init() }
        @objc public var seed: Float {
            get { value.seed }
            set { value.seed = newValue }
        }
        @objc public var count: Int {
            get { value.count }
            set { value.count = newValue }
        }
        @objc public var detail: Int {
            get { value.detail }
            set { value.detail = newValue }
        }
        @objc public var radius: Float {
            get { value.radius }
            set { value.radius = newValue }
        }
        @objc public var height: Float {
            get { value.height }
            set { value.height = newValue }
        }
        @objc public var altitudeMin: Float {
            get { value.altitudeMin }
            set { value.altitudeMin = newValue }
        }
        @objc public var altitudeMax: Float {
            get { value.altitudeMax }
            set { value.altitudeMax = newValue }
        }
        @objc public var minSlope: Float {
            get { value.minSlope }
            set { value.minSlope = newValue }
        }
        @objc public var from: Float {
            get { value.from }
            set { value.from = newValue }
        }
        @objc public var to: Float {
            get { value.to }
            set { value.to = newValue }
        }
    }

    @objc(TSWForestGenerator)
    public final class TSWForestGenerator: NSObject {
        let value: ForestGenerator
        public override init() {
            value = ForestGenerator()
            super.init()
        }
        @objc(initWithOptions:) public init(options: TSWForestGeneratorOptions) {
            value = ForestGenerator(parameters: options.value)
            super.init()
        }
        @objc(buildWithTerrain:) public func build(terrain: TSWTerrainGenerator) -> TSWGroup {
            TSWGroup(group: value.build(terrain: terrain.value))
        }
        @objc(setCameraPosition:) public func setCameraPosition(_ position: TSWVector3) {
            value.setCameraPosition(position.value)
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
