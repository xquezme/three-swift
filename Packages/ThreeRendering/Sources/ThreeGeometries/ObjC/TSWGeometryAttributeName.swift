#if THREE_SWIFT_OBJC
    import Foundation

    @objc(TSWGeometryAttributeName)
    public final class TSWGeometryAttributeName: NSObject {
        let value: GeometryAttributeName

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            value = GeometryAttributeName(rawValue: rawValue) ?? .custom(rawValue)
            super.init()
        }

        init(value: GeometryAttributeName) {
            self.value = value
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }

        @objc(equals:)
        public func equals(_ other: TSWGeometryAttributeName) -> Bool {
            value == other.value
        }

        @objc public static var position: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .position) }
        @objc public static var normal: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .normal) }
        @objc public static var tangent: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .tangent) }
        @objc public static var uv: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .uv) }
        @objc public static var uv1: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .uv1) }
        @objc public static var uv2: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .uv2) }
        @objc public static var uv3: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .uv3) }
        @objc public static var uv4: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .uv4) }
        @objc public static var color: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .color) }
        @objc public static var skinIndex: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .skinIndex) }
        @objc public static var skinWeight: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .skinWeight) }
        @objc public static var lineDistance: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .lineDistance)
        }
        @objc public static var instanceStart: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .instanceStart)
        }
        @objc public static var instanceEnd: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .instanceEnd) }
        @objc public static var instanceColorStart: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .instanceColorStart)
        }
        @objc public static var instanceColorEnd: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .instanceColorEnd)
        }
        @objc public static var instanceDistanceStart: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .instanceDistanceStart)
        }
        @objc public static var instanceDistanceEnd: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .instanceDistanceEnd)
        }
        @objc public static var instanceUVW: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .instanceUVW) }
        @objc public static var partId: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .partId) }
        @objc public static var covariance: TSWGeometryAttributeName { TSWGeometryAttributeName(value: .covariance) }
        @objc public static var sphericalHarmonics1: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .sphericalHarmonics1)
        }
        @objc public static var sphericalHarmonics2: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .sphericalHarmonics2)
        }
        @objc public static var sphericalHarmonics3: TSWGeometryAttributeName {
            TSWGeometryAttributeName(value: .sphericalHarmonics3)
        }
    }
#endif
