#if THREE_SWIFT_OBJC
    import Foundation

    @objc(TSWCurveType)
    public final class TSWCurveType: NSObject {
        let value: CurveType

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            value = CurveType(rawValue: rawValue) ?? .custom(rawValue)
            super.init()
        }

        init(value: CurveType) {
            self.value = value
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }

        @objc(equals:)
        public func equals(_ other: TSWCurveType) -> Bool {
            value == other.value
        }

        @objc public static var curve: TSWCurveType { TSWCurveType(value: .curve) }
        @objc public static var lineCurve: TSWCurveType { TSWCurveType(value: .lineCurve) }
        @objc public static var lineCurve3: TSWCurveType { TSWCurveType(value: .lineCurve3) }
        @objc public static var quadraticBezierCurve: TSWCurveType { TSWCurveType(value: .quadraticBezierCurve) }
        @objc public static var quadraticBezierCurve3: TSWCurveType { TSWCurveType(value: .quadraticBezierCurve3) }
        @objc public static var cubicBezierCurve: TSWCurveType { TSWCurveType(value: .cubicBezierCurve) }
        @objc public static var cubicBezierCurve3: TSWCurveType { TSWCurveType(value: .cubicBezierCurve3) }
        @objc public static var ellipseCurve: TSWCurveType { TSWCurveType(value: .ellipseCurve) }
        @objc public static var arcCurve: TSWCurveType { TSWCurveType(value: .arcCurve) }
        @objc public static var splineCurve: TSWCurveType { TSWCurveType(value: .splineCurve) }
        @objc public static var catmullRomCurve3: TSWCurveType { TSWCurveType(value: .catmullRomCurve3) }
        @objc public static var nurbsCurve: TSWCurveType { TSWCurveType(value: .nurbsCurve) }
        @objc public static var path: TSWCurveType { TSWCurveType(value: .path) }
        @objc public static var shape: TSWCurveType { TSWCurveType(value: .shape) }
        @objc public static var curvePath: TSWCurveType { TSWCurveType(value: .curvePath) }
        @objc public static var shapePath: TSWCurveType { TSWCurveType(value: .shapePath) }
    }
#endif
