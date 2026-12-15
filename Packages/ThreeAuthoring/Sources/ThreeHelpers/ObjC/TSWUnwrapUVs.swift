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

    @objc(TSWUnwrapUVsOptions)
    public final class TSWUnwrapUVsOptions: NSObject {
        var value = UnwrapUVsOptions()
        public override init() { super.init() }
        @objc public var attribute: String {
            get { value.attribute.rawValue }
            set { value.attribute = GeometryAttributeName(newValue) }
        }
        @objc public var resolution: Int {
            get { value.resolution }
            set { value.resolution = newValue }
        }
        @objc public var padding: Int {
            get { value.padding }
            set { value.padding = newValue }
        }
        @objc public var texelsPerUnit: Float {
            get { value.texelsPerUnit }
            set { value.texelsPerUnit = newValue }
        }
        @objc public var useInputUVs: Bool {
            get { value.useInputUVs }
            set { value.useInputUVs = newValue }
        }
    }

    @objc(TSWUnwrapUVsResult)
    public final class TSWUnwrapUVsResult: NSObject {
        let value: UnwrapUVsResult
        init(value: UnwrapUVsResult) {
            self.value = value
            super.init()
        }
        @objc public var attribute: String { value.attribute.rawValue }
        @objc public var resolution: Int { value.resolution }
        @objc public var padding: Int { value.padding }
        @objc public var chartCount: Int { value.charts.count }
        @objc public var meshCount: Int { value.meshes.count }
        @objc public var excludedFaces: Int { value.warnings.excludedFaces }
        @objc public var tinyFaces: Int { value.warnings.tinyFaces }
        @objc public var singleTriangleCharts: Int { value.warnings.singleTriangleCharts }
    }

    @objc(TSWUnwrapUVs)
    public final class TSWUnwrapUVs: NSObject {
        @objc(unwrapRoot:options:) public static func unwrap(
            _ root: TSWObject3D,
            options: TSWUnwrapUVsOptions,
        ) -> TSWUnwrapUVsResult? {
            (root.object).unwrapUVs(options: options.value).map(TSWUnwrapUVsResult.init(value:))
        }
    }
#endif
