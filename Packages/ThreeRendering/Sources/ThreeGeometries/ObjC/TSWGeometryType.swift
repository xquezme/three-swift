#if THREE_SWIFT_OBJC
    import Foundation

    @objc(TSWGeometryType)
    public final class TSWGeometryType: NSObject {
        let value: GeometryType

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            value = GeometryType(rawValue: rawValue) ?? .custom(rawValue)
            super.init()
        }

        init(value: GeometryType) {
            self.value = value
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }

        @objc(equals:)
        public func equals(_ other: TSWGeometryType) -> Bool {
            value == other.value
        }

        @objc public static var bufferGeometry: TSWGeometryType { TSWGeometryType(value: .bufferGeometry) }
        @objc public static var instancedBufferGeometry: TSWGeometryType {
            TSWGeometryType(value: .instancedBufferGeometry)
        }
        @objc public static var boxGeometry: TSWGeometryType { TSWGeometryType(value: .boxGeometry) }
        @objc public static var capsuleGeometry: TSWGeometryType { TSWGeometryType(value: .capsuleGeometry) }
        @objc public static var circleGeometry: TSWGeometryType { TSWGeometryType(value: .circleGeometry) }
        @objc public static var coneGeometry: TSWGeometryType { TSWGeometryType(value: .coneGeometry) }
        @objc public static var cylinderGeometry: TSWGeometryType { TSWGeometryType(value: .cylinderGeometry) }
        @objc public static var dodecahedronGeometry: TSWGeometryType { TSWGeometryType(value: .dodecahedronGeometry) }
        @objc public static var edgesGeometry: TSWGeometryType { TSWGeometryType(value: .edgesGeometry) }
        @objc public static var extrudeGeometry: TSWGeometryType { TSWGeometryType(value: .extrudeGeometry) }
        @objc public static var icosahedronGeometry: TSWGeometryType { TSWGeometryType(value: .icosahedronGeometry) }
        @objc public static var latheGeometry: TSWGeometryType { TSWGeometryType(value: .latheGeometry) }
        @objc public static var loftGeometry: TSWGeometryType { TSWGeometryType(value: .loftGeometry) }
        @objc public static var octahedronGeometry: TSWGeometryType { TSWGeometryType(value: .octahedronGeometry) }
        @objc public static var parametricGeometry: TSWGeometryType { TSWGeometryType(value: .parametricGeometry) }
        @objc public static var planeGeometry: TSWGeometryType { TSWGeometryType(value: .planeGeometry) }
        @objc public static var polyhedronGeometry: TSWGeometryType { TSWGeometryType(value: .polyhedronGeometry) }
        @objc public static var ringGeometry: TSWGeometryType { TSWGeometryType(value: .ringGeometry) }
        @objc public static var roundedBoxGeometry: TSWGeometryType { TSWGeometryType(value: .roundedBoxGeometry) }
        @objc public static var shapeGeometry: TSWGeometryType { TSWGeometryType(value: .shapeGeometry) }
        @objc public static var sphereGeometry: TSWGeometryType { TSWGeometryType(value: .sphereGeometry) }
        @objc public static var teapotGeometry: TSWGeometryType { TSWGeometryType(value: .teapotGeometry) }
        @objc public static var tetrahedronGeometry: TSWGeometryType { TSWGeometryType(value: .tetrahedronGeometry) }
        @objc public static var torusGeometry: TSWGeometryType { TSWGeometryType(value: .torusGeometry) }
        @objc public static var torusKnotGeometry: TSWGeometryType { TSWGeometryType(value: .torusKnotGeometry) }
        @objc public static var tubeGeometry: TSWGeometryType { TSWGeometryType(value: .tubeGeometry) }
        @objc public static var wireframeGeometry: TSWGeometryType { TSWGeometryType(value: .wireframeGeometry) }
    }
#endif
