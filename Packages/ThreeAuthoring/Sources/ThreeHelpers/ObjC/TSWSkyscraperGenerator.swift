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

    @objc(TSWSkyscraperGeneratorOptions)
    public final class TSWSkyscraperGeneratorOptions: NSObject {
        var value = SkyscraperGenerator.Options()
        public override init() { super.init() }
        @objc public var seed: Float {
            get { value.seed }
            set { value.seed = newValue }
        }
        @objc public var totalHeight: Float {
            get { value.totalHeight }
            set { value.totalHeight = newValue }
        }
        @objc public var floorHeight: Float {
            get { value.floorHeight }
            set { value.floorHeight = newValue }
        }
        @objc public var bayWidth: Float {
            get { value.bayWidth }
            set { value.bayWidth = newValue }
        }
        @objc public var width: Float {
            get { value.width }
            set { value.width = newValue }
        }
        @objc public var depth: Float {
            get { value.depth }
            set { value.depth = newValue }
        }
    }

    @objc(TSWSkyscraperGenerator)
    public final class TSWSkyscraperGenerator: NSObject {
        let value: SkyscraperGenerator
        public override init() {
            value = SkyscraperGenerator()
            super.init()
        }
        @objc(initWithOptions:material:) public init(options: TSWSkyscraperGeneratorOptions, material: TSWMaterial?) {
            value = SkyscraperGenerator(parameters: options.value, material: material?.material)
            super.init()
        }
        @objc public func build() -> TSWMesh { TSWMesh(mesh: value.build()) }
        @objc public func rebuild() -> TSWMesh { TSWMesh(mesh: value.rebuild()) }
        @objc public func dispose() { value.dispose() }
        @objc(pickBuildingColorWithSeed:) public static func pickBuildingColor(_ seed: Float) -> Int {
            seed.pickBuildingColor()
        }
        @objc public static var buildingPalette: [NSNumber] { ThreeHelpers.buildingPalette.map { NSNumber(value: $0) } }
    }
#endif
