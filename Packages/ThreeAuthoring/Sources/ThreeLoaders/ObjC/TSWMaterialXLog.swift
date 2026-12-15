#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWMaterialXLogEntry)
    public final class TSWMaterialXLogEntry: NSObject {
        let value: MaterialXLogEntry
        init(value: MaterialXLogEntry) {
            self.value = value
            super.init()
        }
        @objc public var code: String { value.code }
        @objc public var severity: TSWMaterialXLogSeverity { TSWMaterialXLogSeverity(value: value.severity) }
        @objc public var message: String { value.message }
        @objc public var nodeName: String? { value.nodeName }
    }

    @objc(TSWMaterialXLog)
    public final class TSWMaterialXLog: NSObject {
        let value = MaterialXLog()
        public override init() { super.init() }
        @objc public var entryCount: Int { value.entries.count }
        @objc public var errorCount: Int { value.errors.count }
        @objc public var warningCount: Int { value.warnings.count }
        @objc public var entries: [TSWMaterialXLogEntry] { value.entries.map(TSWMaterialXLogEntry.init(value:)) }
        @objc public var errors: [TSWMaterialXLogEntry] { value.errors.map(TSWMaterialXLogEntry.init(value:)) }
        @objc public var warnings: [TSWMaterialXLogEntry] { value.warnings.map(TSWMaterialXLogEntry.init(value:)) }
        @objc(addCodeName:message:nodeName:) public func add(codeName: String, message: String, nodeName: String?) {
            value.add(codeName: codeName, message: message, nodeName: nodeName)
        }
        @objc public static var missingMaterialCode: String { MaterialXLogCodes.missingMaterial.label }
        @objc public static var textureLoadFailedCode: String { MaterialXLogCodes.textureLoadFailed.label }
    }
#endif
