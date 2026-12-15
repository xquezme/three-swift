#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWLineCap)
    public final class TSWLineCap: NSObject {
        let value: LineCap
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = LineCap(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .round
                valid = false
            }
            super.init()
        }

        init(value: LineCap) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWLineCap) -> Bool {
            value == other.value
        }
        @objc public static var butt: TSWLineCap { TSWLineCap(value: .butt) }
        @objc public static var round: TSWLineCap { TSWLineCap(value: .round) }
        @objc public static var square: TSWLineCap { TSWLineCap(value: .square) }
    }

    @objc(TSWLineJoin)
    public final class TSWLineJoin: NSObject {
        let value: LineJoin
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = LineJoin(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .round
                valid = false
            }
            super.init()
        }

        init(value: LineJoin) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWLineJoin) -> Bool {
            value == other.value
        }
        @objc public static var round: TSWLineJoin { TSWLineJoin(value: .round) }
        @objc public static var bevel: TSWLineJoin { TSWLineJoin(value: .bevel) }
        @objc public static var miter: TSWLineJoin { TSWLineJoin(value: .miter) }
    }

#endif
