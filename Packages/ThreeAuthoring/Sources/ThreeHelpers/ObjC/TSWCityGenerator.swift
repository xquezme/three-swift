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

    @objc(TSWCityGeneratorOptions)
    public final class TSWCityGeneratorOptions: NSObject {
        var value = CityGenerator.Options()
        public override init() { super.init() }
        @objc public var seed: Float {
            get { value.seed }
            set { value.seed = newValue }
        }
        @objc public var street: Float {
            get { value.street }
            set { value.street = newValue }
        }
        @objc public var lot: Float {
            get { value.lot }
            set { value.lot = newValue }
        }
        @objc public var lotsX: Int {
            get { value.lotsX }
            set { value.lotsX = newValue }
        }
        @objc public var lotsZ: Int {
            get { value.lotsZ }
            set { value.lotsZ = newValue }
        }
        @objc public var blocksX: Int {
            get { value.blocksX }
            set { value.blocksX = newValue }
        }
        @objc public var blocksZ: Int {
            get { value.blocksZ }
            set { value.blocksZ = newValue }
        }
        @objc public var curbHeight: Float {
            get { value.curbHeight }
            set { value.curbHeight = newValue }
        }
        @objc public var sidewalkWidth: Float {
            get { value.sidewalkWidth }
            set { value.sidewalkWidth = newValue }
        }
    }

    @objc(TSWCityGenerator)
    public final class TSWCityGenerator: NSObject {
        let value: CityGenerator
        public override init() {
            value = CityGenerator()
            super.init()
        }
        @objc(initWithOptions:) public init(options: TSWCityGeneratorOptions) {
            value = CityGenerator(parameters: options.value)
            super.init()
        }
        @objc public var towerCount: Int { value.towers.count }
        @objc public var blockWidth: Float { value.layout.blockW }
        @objc public var blockDepth: Float { value.layout.blockD }
        @objc public var cityWidth: Float { value.layout.cityW }
        @objc public var cityDepth: Float { value.layout.cityD }
        @objc public func build() -> TSWGroup { TSWGroup(group: value.build()) }
        @objc public func buildProxy() -> TSWObject3D { TSWObject3D(object: value.buildProxy()) }
        @objc public func dispose() { value.dispose() }
    }
#endif
