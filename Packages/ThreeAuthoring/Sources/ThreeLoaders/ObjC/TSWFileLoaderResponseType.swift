#if THREE_SWIFT_OBJC
    import CoreGraphics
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

    @objc(TSWFileLoaderResponseType)
    public final class TSWFileLoaderResponseType: NSObject {
        let value: FileLoaderResponseType
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = FileLoaderResponseType(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .automatic
                valid = false
            }
            super.init()
        }

        init(value: FileLoaderResponseType) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWFileLoaderResponseType) -> Bool {
            value == other.value
        }
        @objc public static var automatic: TSWFileLoaderResponseType { TSWFileLoaderResponseType(value: .automatic) }
        @objc public static var text: TSWFileLoaderResponseType { TSWFileLoaderResponseType(value: .text) }
        @objc public static var arrayBuffer: TSWFileLoaderResponseType {
            TSWFileLoaderResponseType(value: .arrayBuffer)
        }
        @objc public static var json: TSWFileLoaderResponseType { TSWFileLoaderResponseType(value: .json) }
        @objc public static var blob: TSWFileLoaderResponseType { TSWFileLoaderResponseType(value: .blob) }
    }
#endif
