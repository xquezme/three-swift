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

    @objc(TSWImageOrientation)
    public final class TSWImageOrientation: NSObject {
        let value: ImageOrientation
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = ImageOrientation(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .none
                valid = false
            }
            super.init()
        }

        init(value: ImageOrientation) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWImageOrientation) -> Bool {
            value == other.value
        }
        @objc public static var none: TSWImageOrientation { TSWImageOrientation(value: .none) }
        @objc public static var flipY: TSWImageOrientation { TSWImageOrientation(value: .flipY) }
    }

    @objc(TSWImagePremultiplyAlpha)
    public final class TSWImagePremultiplyAlpha: NSObject {
        let value: ImagePremultiplyAlpha
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = ImagePremultiplyAlpha(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .none
                valid = false
            }
            super.init()
        }

        init(value: ImagePremultiplyAlpha) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWImagePremultiplyAlpha) -> Bool {
            value == other.value
        }
        @objc public static var none: TSWImagePremultiplyAlpha { TSWImagePremultiplyAlpha(value: .none) }
        @objc public static var premultiply: TSWImagePremultiplyAlpha { TSWImagePremultiplyAlpha(value: .premultiply) }
        @objc public static var `default`: TSWImagePremultiplyAlpha { TSWImagePremultiplyAlpha(value: .`default`) }
    }

    @objc(TSWTextDirection)
    public final class TSWTextDirection: NSObject {
        let value: TextDirection
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = TextDirection(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .ltr
                valid = false
            }
            super.init()
        }

        init(value: TextDirection) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWTextDirection) -> Bool {
            value == other.value
        }
        @objc public static var ltr: TSWTextDirection { TSWTextDirection(value: .ltr) }
        @objc public static var rtl: TSWTextDirection { TSWTextDirection(value: .rtl) }
        @objc public static var tb: TSWTextDirection { TSWTextDirection(value: .tb) }
    }

    @objc(TSWMaterialXLogSeverity)
    public final class TSWMaterialXLogSeverity: NSObject {
        let value: MaterialXLogSeverity
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = MaterialXLogSeverity(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .error
                valid = false
            }
            super.init()
        }

        init(value: MaterialXLogSeverity) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWMaterialXLogSeverity) -> Bool {
            value == other.value
        }
        @objc public static var error: TSWMaterialXLogSeverity { TSWMaterialXLogSeverity(value: .error) }
        @objc public static var warning: TSWMaterialXLogSeverity { TSWMaterialXLogSeverity(value: .warning) }
    }

    @objc(TSWUSDAUpAxis)
    public final class TSWUSDAUpAxis: NSObject {
        let value: USDAUpAxis
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = USDAUpAxis(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .y
                valid = false
            }
            super.init()
        }

        init(value: USDAUpAxis) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWUSDAUpAxis) -> Bool {
            value == other.value
        }
        @objc public static var y: TSWUSDAUpAxis { TSWUSDAUpAxis(value: .y) }
        @objc public static var z: TSWUSDAUpAxis { TSWUSDAUpAxis(value: .z) }
    }

    @objc(TSWUSDABindMaterialAs)
    public final class TSWUSDABindMaterialAs: NSObject {
        let value: USDABindMaterialAs
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = USDABindMaterialAs(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .weakerThanDescendants
                valid = false
            }
            super.init()
        }

        init(value: USDABindMaterialAs) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWUSDABindMaterialAs) -> Bool {
            value == other.value
        }
        @objc public static var weakerThanDescendants: TSWUSDABindMaterialAs {
            TSWUSDABindMaterialAs(value: .weakerThanDescendants)
        }
        @objc public static var strongerThanDescendants: TSWUSDABindMaterialAs {
            TSWUSDABindMaterialAs(value: .strongerThanDescendants)
        }
    }

    @objc(TSWEXRHeaderCompression)
    public final class TSWEXRHeaderCompression: NSObject {
        let value: EXRHeader.Compression
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = EXRHeader.Compression(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .noCompression
                valid = false
            }
            super.init()
        }

        init(value: EXRHeader.Compression) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWEXRHeaderCompression) -> Bool {
            value == other.value
        }
        @objc public static var noCompression: TSWEXRHeaderCompression {
            TSWEXRHeaderCompression(value: .noCompression)
        }
        @objc public static var rle: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .rle) }
        @objc public static var zips: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .zips) }
        @objc public static var zip: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .zip) }
        @objc public static var piz: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .piz) }
        @objc public static var pxr24: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .pxr24) }
        @objc public static var b44: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .b44) }
        @objc public static var b44a: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .b44a) }
        @objc public static var dwaa: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .dwaa) }
        @objc public static var dwab: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .dwab) }
        @objc public static var unknown: TSWEXRHeaderCompression { TSWEXRHeaderCompression(value: .unknown) }
    }

    @objc(TSWEXRHeaderLineOrder)
    public final class TSWEXRHeaderLineOrder: NSObject {
        let value: EXRHeader.LineOrder
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = EXRHeader.LineOrder(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .increasingY
                valid = false
            }
            super.init()
        }

        init(value: EXRHeader.LineOrder) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWEXRHeaderLineOrder) -> Bool {
            value == other.value
        }
        @objc public static var increasingY: TSWEXRHeaderLineOrder { TSWEXRHeaderLineOrder(value: .increasingY) }
        @objc public static var decreasingY: TSWEXRHeaderLineOrder { TSWEXRHeaderLineOrder(value: .decreasingY) }
        @objc public static var randomY: TSWEXRHeaderLineOrder { TSWEXRHeaderLineOrder(value: .randomY) }
    }

    @objc(TSWGPGPUBufferSlot)
    public final class TSWGPGPUBufferSlot: NSObject {
        let value: GPGPUBufferSlot
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = GPGPUBufferSlot(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .data
                valid = false
            }
            super.init()
        }

        init(value: GPGPUBufferSlot) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWGPGPUBufferSlot) -> Bool {
            value == other.value
        }
        @objc public static var data: TSWGPGPUBufferSlot { TSWGPGPUBufferSlot(value: .data) }
        @objc public static var temp: TSWGPGPUBufferSlot { TSWGPGPUBufferSlot(value: .temp) }
    }

#endif
