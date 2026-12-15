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

    extension Dictionary where Key == String, Value == Float {
        fileprivate func cityDefaults() -> [String: NSNumber] {
            var result: [String: NSNumber] = [:]
            for (key, value) in self { result[key] = NSNumber(value: value) }
            return result
        }
    }

    extension Array where Element == TSWMatrix4 {
        fileprivate func cityPlacements() -> [Matrix4] {
            self.map(\.value)
        }
    }

    @objc(TSWCityGeneratorUtils)
    public final class TSWCityGeneratorUtils: NSObject {
        @objc(part:partId:)
        public static func part(_ geometry: TSWGeometry, partId: Int) -> TSWBufferGeometry {
            TSWBufferGeometry(bufferGeometry: CityGeneratorUtils.part(geometry.geometry, partId))
        }
    }

    @objc(TSWBenchGenerator)
    public final class TSWBenchGenerator: NSObject {
        private let generator: BenchGenerator

        public override init() {
            generator = BenchGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            generator = BenchGenerator(parameters: TSWCityGeneratorsPrivateSupport.cityParameters(parameters))
            super.init()
        }

        @objc public static func defaults() -> [String: NSNumber] { (BenchGenerator.defaults).cityDefaults() }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build((placements).cityPlacements()))
        }

        @objc public func dispose() { generator.dispose() }
    }

    @objc(TSWHydrantGenerator)
    public final class TSWHydrantGenerator: NSObject {
        private let generator: HydrantGenerator

        public override init() {
            generator = HydrantGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            generator = HydrantGenerator(parameters: TSWCityGeneratorsPrivateSupport.cityParameters(parameters))
            super.init()
        }

        @objc public static func defaults() -> [String: NSNumber] { (HydrantGenerator.defaults).cityDefaults() }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build((placements).cityPlacements()))
        }

        @objc public func dispose() { generator.dispose() }
    }

    @objc(TSWStreetlightGenerator)
    public final class TSWStreetlightGenerator: NSObject {
        private let generator: StreetlightGenerator

        public override init() {
            generator = StreetlightGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            generator = StreetlightGenerator(parameters: TSWCityGeneratorsPrivateSupport.cityParameters(parameters))
            super.init()
        }

        @objc public static func defaults() -> [String: NSNumber] { (StreetlightGenerator.defaults).cityDefaults() }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build((placements).cityPlacements()))
        }

        @objc public func dispose() { generator.dispose() }
    }

    @objc(TSWTrafficlightGenerator)
    public final class TSWTrafficlightGenerator: NSObject {
        private let generator: TrafficlightGenerator

        public override init() {
            generator = TrafficlightGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            generator = TrafficlightGenerator(parameters: TSWCityGeneratorsPrivateSupport.cityParameters(parameters))
            super.init()
        }

        @objc public static func defaults() -> [String: NSNumber] { (TrafficlightGenerator.defaults).cityDefaults() }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build((placements).cityPlacements()))
        }

        @objc public func dispose() { generator.dispose() }
    }

    @objc(TSWTrashcanGenerator)
    public final class TSWTrashcanGenerator: NSObject {
        private let generator: TrashcanGenerator

        public override init() {
            generator = TrashcanGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            generator = TrashcanGenerator(parameters: TSWCityGeneratorsPrivateSupport.cityParameters(parameters))
            super.init()
        }

        @objc public static func defaults() -> [String: NSNumber] { (TrashcanGenerator.defaults).cityDefaults() }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build((placements).cityPlacements()))
        }

        @objc public func dispose() { generator.dispose() }
    }

    private enum TSWCityGeneratorsPrivateSupport {
        fileprivate static func cityParameters(_ values: [String: NSNumber]?) -> [String: Float] {
            guard let values else { return [:] }
            var result: [String: Float] = [:]
            for (key, value) in values { result[key] = Float(value.doubleValue) }
            return result
        }
    }
#endif
