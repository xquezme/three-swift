#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeShaderTranspiler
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
    import ThreeShaderTranspiler
    import ThreeCore
    import ThreeMath

    @objc(TSWTranspilerUtils)
    public final class TSWTranspilerUtils: NSObject {
        @objc public static func isPrimitive(_ value: String) -> Bool { TranspilerUtils.isPrimitive(value) }
        @objc public static func isBuiltinType(_ value: String) -> Bool { TranspilerUtils.isBuiltinType(value) }
        @objc public static func toFloatType(_ type: String) -> String { TranspilerUtils.toFloatType(type) }
        @objc public static func isExpression() -> Bool { TranspilerUtils.isExpression(TranspilerStatementInfo()) }
    }
#endif
