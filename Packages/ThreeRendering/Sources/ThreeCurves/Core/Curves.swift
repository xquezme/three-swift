@_spi(ThreeSwiftInternal) import ThreeMath

/// Resolves curve type names during deserialization.
enum Curves: Sendable {
    static let typeNames: [String] = [
        "ArcCurve",
        "CatmullRomCurve3",
        "CubicBezierCurve",
        "CubicBezierCurve3",
        "EllipseCurve",
        "LineCurve",
        "LineCurve3",
        "QuadraticBezierCurve",
        "QuadraticBezierCurve3",
        "SplineCurve",
    ]
    static func makeCurve2D(_ type: CurveType) -> Curve<Vector2>? {
        switch type {
        case .arcCurve: ArcCurve()
        case .cubicBezierCurve: CubicBezierCurve()
        case .ellipseCurve: EllipseCurve()
        case .lineCurve: LineCurve()
        case .quadraticBezierCurve: QuadraticBezierCurve()
        case .splineCurve: SplineCurve()
        default: nil
        }
    }
    static func makeCurve3D(_ type: CurveType) -> Curve<Vector3>? {
        switch type {
        case .catmullRomCurve3: CatmullRomCurve3()
        case .cubicBezierCurve3: CubicBezierCurve3()
        case .lineCurve3: LineCurve3()
        case .quadraticBezierCurve3: QuadraticBezierCurve3()
        default: nil
        }
    }
}
