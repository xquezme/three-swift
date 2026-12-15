#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWVolumeRenderShader1)
    public final class TSWVolumeRenderShader1: NSObject {
        let value = VolumeRenderShader1()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWSidewalkGenerator)
    public final class TSWSidewalkGenerator: NSObject {
        private let generator: SidewalkGenerator

        public override init() {
            generator = SidewalkGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            var converted: [String: Float] = [:]
            for (key, value) in parameters ?? [:] { converted[key] = Float(value.doubleValue) }
            generator = SidewalkGenerator(parameters: converted)
            super.init()
        }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build(placements.map(\.value)))
        }

        @objc public func dispose() { generator.dispose() }
    }

    @objc(TSWStreetTreeGenerator)
    public final class TSWStreetTreeGenerator: NSObject {
        private let generator: StreetTreeGenerator

        public override init() {
            generator = StreetTreeGenerator()
            super.init()
        }

        @objc(initWithParameters:)
        public init(parameters: [String: NSNumber]?) {
            var converted: [String: Float] = [:]
            for (key, value) in parameters ?? [:] { converted[key] = Float(value.doubleValue) }
            generator = StreetTreeGenerator(parameters: converted)
            super.init()
        }

        @objc(buildWithPlacements:)
        public func build(_ placements: [TSWMatrix4]) -> TSWObject3D {
            TSWObject3D(object: generator.build(placements.map(\.value)))
        }

        @objc public func dispose() { generator.dispose() }
    }

    @objc(TSWSMAAEdgesShader)
    public final class TSWSMAAEdgesShader: NSObject {
        let value = SMAAEdgesShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWSMAAWeightsShader)
    public final class TSWSMAAWeightsShader: NSObject {
        let value = SMAAWeightsShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWSMAABlendShader)
    public final class TSWSMAABlendShader: NSObject {
        let value = SMAABlendShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }
#endif
