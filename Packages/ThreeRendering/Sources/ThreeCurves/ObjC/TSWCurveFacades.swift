#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCurves
    import ThreeCore
    import ThreeMath

    @objc(TSWFrenetFrames)
    public final class TSWFrenetFrames: NSObject {
        var value: FrenetFrames

        public override init() {
            value = FrenetFrames()
            super.init()
        }

        @objc(initWithTangents:normals:binormals:)
        public init(tangents: [TSWVector3], normals: [TSWVector3], binormals: [TSWVector3]) {
            value = FrenetFrames(
                tangents: tangents.map(\.value),
                normals: normals.map(\.value),
                binormals: binormals.map(\.value),
            )
            super.init()
        }

        init(value: FrenetFrames) {
            self.value = value
            super.init()
        }

        @objc public var tangents: [TSWVector3] {
            get { value.tangents.map(TSWVector3.init(value:)) }
            set { value.tangents = newValue.map(\.value) }
        }

        @objc public var normals: [TSWVector3] {
            get { value.normals.map(TSWVector3.init(value:)) }
            set { value.normals = newValue.map(\.value) }
        }

        @objc public var binormals: [TSWVector3] {
            get { value.binormals.map(TSWVector3.init(value:)) }
            set { value.binormals = newValue.map(\.value) }
        }
    }

    @objc(TSWCurve)
    public class TSWCurve: NSObject {
        let curve: Curve<Vector3>

        init(curve: Curve<Vector3>) {
            self.curve = curve
            super.init()
        }

        @objc public override init() {
            curve = Curve<Vector3>()
            super.init()
        }

        @objc(initWithCurve3:)
        public convenience init(curve3: TSWCurve3) {
            self.init(curve: curve3.curve)
        }

        @objc public var type: String {
            get { curve.type.rawValue }
            set { curve.type = CurveType(newValue) }
        }

        @objc public var arcLengthDivisions: Int {
            get { curve.arcLengthDivisions }
            set { curve.arcLengthDivisions = newValue }
        }

        @objc public var needsUpdate: Bool {
            get { curve.needsUpdate }
            set { curve.needsUpdate = newValue }
        }

        @objc public func getPoint(_ t: Float) -> TSWVector3 {
            TSWVector3(value: curve.getPoint(t))
        }

        @objc(getPoint:optionalTarget:)
        public func getPoint(_ t: Float, optionalTarget: TSWVector3) -> TSWVector3 {
            var point = optionalTarget.value
            _ = curve.getPoint(t, &point)
            optionalTarget.value = point
            return TSWVector3(value: point)
        }

        @objc public func getPointAt(_ u: Float) -> TSWVector3 {
            TSWVector3(value: curve.getPointAt(u))
        }

        @objc(getPointAt:optionalTarget:)
        public func getPointAt(_ u: Float, optionalTarget: TSWVector3) -> TSWVector3 {
            var point = optionalTarget.value
            _ = curve.getPointAt(u, &point)
            optionalTarget.value = point
            return TSWVector3(value: point)
        }

        @objc public func getTangent(_ t: Float) -> TSWVector3 {
            TSWVector3(value: curve.getTangent(t))
        }

        @objc(getTangent:optionalTarget:)
        public func getTangent(_ t: Float, optionalTarget: TSWVector3) -> TSWVector3 {
            var tangent = optionalTarget.value
            _ = curve.getTangent(t, &tangent)
            optionalTarget.value = tangent
            return TSWVector3(value: tangent)
        }

        @objc public func getTangentAt(_ u: Float) -> TSWVector3 {
            TSWVector3(value: curve.getTangentAt(u))
        }

        @objc(getTangentAt:optionalTarget:)
        public func getTangentAt(_ u: Float, optionalTarget: TSWVector3) -> TSWVector3 {
            var tangent = optionalTarget.value
            _ = curve.getTangentAt(u, &tangent)
            optionalTarget.value = tangent
            return TSWVector3(value: tangent)
        }

        @objc public func getPoints() -> [TSWVector3] {
            curve.getPoints().map(TSWVector3.init(value:))
        }

        @objc(getPointsWithDivisions:)
        public func getPoints(divisions: Int) -> [TSWVector3] {
            curve.getPoints(divisions).map(TSWVector3.init(value:))
        }

        @objc public func getSpacedPoints() -> [TSWVector3] {
            curve.getSpacedPoints().map(TSWVector3.init(value:))
        }

        @objc(getSpacedPointsWithDivisions:)
        public func getSpacedPoints(divisions: Int) -> [TSWVector3] {
            curve.getSpacedPoints(divisions).map(TSWVector3.init(value:))
        }

        @objc public func getLength() -> Float { curve.getLength() }
        @objc public func getLengths() -> [Float] { curve.getLengths() }

        @objc(getLengthsWithDivisions:)
        public func getLengths(divisions: Int) -> [Float] { curve.getLengths(divisions) }

        @objc public func updateArcLengths() { curve.updateArcLengths() }
        @objc public func getUtoTmapping(_ u: Float) -> Float { curve.getUtoTmapping(u) }

        @objc(getUtoTmapping:distance:)
        public func getUtoTmapping(_ u: Float, distance: Float) -> Float {
            curve.getUtoTmapping(u, distance)
        }

        @objc public func clone() -> TSWCurve {
            TSWCurve(curve: curve.clone())
        }

        @objc(copy:)
        @discardableResult
        public func copy(_ source: TSWCurve) -> TSWCurve {
            curve.copy(source.curve)
            return self
        }

        @objc public func toJSON() -> [String: Any] { curve.toJSON() }

        @objc(fromJSON:)
        @discardableResult
        public func fromJSON(_ json: [String: Any]) -> TSWCurve {
            curve.fromJSON(json)
            return self
        }

        @objc(computeFrenetFramesWithSegments:)
        public func computeFrenetFrames(segments: Int) -> TSWFrenetFrames {
            TSWFrenetFrames(value: curve.computeFrenetFrames(segments, false))
        }

        @objc(computeFrenetFramesWithSegments:closed:)
        public func computeFrenetFrames(segments: Int, closed: Bool) -> TSWFrenetFrames {
            TSWFrenetFrames(value: curve.computeFrenetFrames(segments, closed))
        }
    }

    @objc(TSWCurvePath)
    public final class TSWCurvePath: TSWCurve {
        private var path: CurvePath<Vector3> { curve as! CurvePath<Vector3> }

        @objc public override init() {
            super.init(curve: CurvePath<Vector3>())
        }

        @objc public var curves: [TSWCurve3] {
            get { path.curves.map { TSWCurve3(curve: $0) } }
            set { path.curves = newValue.map(\.curve) }
        }

        @objc public var autoClose: Bool {
            get { path.autoClose }
            set { path.autoClose = newValue }
        }

        @objc(addCurve:)
        public func add(_ curve: TSWCurve3) {
            path.add(curve.curve)
        }

        @objc public func closePath() -> TSWCurvePath {
            _ = path.closePath()
            return self
        }

        @objc public func getCurveLengths() -> [Float] {
            path.getCurveLengths()
        }

        @objc public override func getPoints() -> [TSWVector3] {
            path.getPoints().map(TSWVector3.init(value:))
        }

        @objc(getPointsWithDivisions:)
        public override func getPoints(divisions: Int) -> [TSWVector3] {
            path.getPoints(divisions).map(TSWVector3.init(value:))
        }

        @objc public override func getSpacedPoints() -> [TSWVector3] {
            path.getSpacedPoints().map(TSWVector3.init(value:))
        }

        @objc(getSpacedPointsWithDivisions:)
        public override func getSpacedPoints(divisions: Int) -> [TSWVector3] {
            path.getSpacedPoints(divisions).map(TSWVector3.init(value:))
        }
    }

    @objc(TSWCurves)
    public final class TSWCurves: NSObject {
        @objc public static let typeNames: [String] = [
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

        @objc(makeCurve2DWithType:)
        public static func makeCurve2D(_ type: String) -> TSWCurve2? {
            switch type {
            case "ArcCurve":
                return TSWArcCurve(radius: 1, startAngle: 0, endAngle: Float.pi * 2, clockwise: false)
            case "CubicBezierCurve":
                return TSWCubicBezierCurve(v0: TSWVector2(), v1: TSWVector2(), v2: TSWVector2(), v3: TSWVector2())
            case "EllipseCurve":
                return TSWEllipseCurve(
                    xRadius: 1,
                    yRadius: 1,
                    startAngle: 0,
                    endAngle: Float.pi * 2,
                    clockwise: false,
                    rotation: 0,
                )
            case "LineCurve":
                return TSWLineCurve(v1: TSWVector2(), v2: TSWVector2())
            case "QuadraticBezierCurve":
                return TSWQuadraticBezierCurve(v0: TSWVector2(), v1: TSWVector2(), v2: TSWVector2())
            case "SplineCurve":
                return TSWSplineCurve(points: [])
            default:
                return nil
            }
        }

        @objc(makeCurve3DWithType:)
        public static func makeCurve3D(_ type: String) -> TSWCurve3? {
            switch type {
            case "CatmullRomCurve3":
                return TSWCatmullRomCurve3(points: [], closed: false)
            case "CubicBezierCurve3":
                return TSWCubicBezierCurve3(v0: TSWVector3(), v1: TSWVector3(), v2: TSWVector3(), v3: TSWVector3())
            case "LineCurve3":
                return TSWLineCurve3(v1: TSWVector3(), v2: TSWVector3())
            case "QuadraticBezierCurve3":
                return TSWQuadraticBezierCurve3(v0: TSWVector3(), v1: TSWVector3(), v2: TSWVector3())
            default:
                return nil
            }
        }
    }

    @objc(TSWInterpolations)
    public final class TSWInterpolations: NSObject {
        @objc(catmullRomT:p0:p1:p2:p3:)
        public static func catmullRom(
            _ t: Float,
            _ p0: Float,
            _ p1: Float,
            _ p2: Float,
            _ p3: Float,
        ) -> Float {
            Interpolations.CatmullRom(t, p0, p1, p2, p3)
        }

        @objc(quadraticBezierT:p0:p1:p2:)
        public static func quadraticBezier(
            _ t: Float,
            _ p0: Float,
            _ p1: Float,
            _ p2: Float,
        ) -> Float {
            Interpolations.QuadraticBezier(t, p0, p1, p2)
        }

        @objc(cubicBezierT:p0:p1:p2:p3:)
        public static func cubicBezier(
            _ t: Float,
            _ p0: Float,
            _ p1: Float,
            _ p2: Float,
            _ p3: Float,
        ) -> Float {
            Interpolations.CubicBezier(t, p0, p1, p2, p3)
        }
    }

    @objc(TSWNURBSUtils)
    public final class TSWNURBSUtils: NSObject {
        @objc(findSpanWithP:u:uKnots:)
        public static func findSpan(_ p: Int, _ u: Float, _ U: [Float]) -> Int {
            NURBSUtils.findSpan(p, u, U)
        }

        @objc(calcBasisFunctionsWithSpan:u:p:uKnots:)
        public static func calcBasisFunctions(_ span: Int, _ u: Float, _ p: Int, _ U: [Float]) -> [Float] {
            NURBSUtils.calcBasisFunctions(span, u, p, U)
        }

        @objc(calcBSplinePointWithP:uKnots:controlPoints:u:)
        public static func calcBSplinePoint(
            _ p: Int,
            _ U: [Float],
            _ P: [TSWVector4],
            _ u: Float,
        ) -> TSWVector4 {
            TSWVector4(value: NURBSUtils.calcBSplinePoint(p, U, P.map(\.value), u))
        }

        @objc(calcBasisFunctionDerivativesWithSpan:u:p:n:uKnots:)
        public static func calcBasisFunctionDerivatives(
            _ span: Int,
            _ u: Float,
            _ p: Int,
            _ n: Int,
            _ U: [Float],
        ) -> [[Float]] {
            NURBSUtils.calcBasisFunctionDerivatives(span, u, p, n, U)
        }

        @objc(calcBSplineDerivativesWithP:uKnots:controlPoints:u:nd:)
        public static func calcBSplineDerivatives(
            _ p: Int,
            _ U: [Float],
            _ P: [TSWVector4],
            _ u: Float,
            _ nd: Int,
        ) -> [TSWVector4] {
            NURBSUtils.calcBSplineDerivatives(p, U, P.map(\.value), u, nd)
                .map(TSWVector4.init(value:))
        }

        @objc(calcKoverIWithK:i:)
        public static func calcKoverI(_ k: Int, _ i: Int) -> Float {
            NURBSUtils.calcKoverI(k, i)
        }

        @objc(calcRationalCurveDerivativesWithPders:)
        public static func calcRationalCurveDerivatives(_ Pders: [TSWVector4]) -> [TSWVector3] {
            NURBSUtils.calcRationalCurveDerivatives(Pders.map(\.value))
                .map(TSWVector3.init(value:))
        }

        @objc(calcNURBSDerivativesWithP:uKnots:controlPoints:u:nd:)
        public static func calcNURBSDerivatives(
            _ p: Int,
            _ U: [Float],
            _ P: [TSWVector4],
            _ u: Float,
            _ nd: Int,
        ) -> [TSWVector3] {
            NURBSUtils.calcNURBSDerivatives(p, U, P.map(\.value), u, nd)
                .map(TSWVector3.init(value:))
        }

        @objc(calcSurfacePointWithP:q:uKnots:vKnots:controlPoints:u:v:target:)
        public static func calcSurfacePoint(
            _ p: Int,
            _ q: Int,
            _ U: [Float],
            _ V: [Float],
            _ P: [[TSWVector4]],
            _ u: Float,
            _ v: Float,
            _ target: TSWVector3,
        ) -> TSWVector3 {
            var result = target.value
            NURBSUtils.calcSurfacePoint(
                p,
                q,
                U,
                V,
                P.map { $0.map(\.value) },
                u,
                v,
                &result,
            )
            target.value = result
            return TSWVector3(value: result)
        }

        @objc(calcVolumePointWithP:q:r:uKnots:vKnots:wKnots:controlPoints:u:v:w:target:)
        public static func calcVolumePoint(
            _ p: Int,
            _ q: Int,
            _ r: Int,
            _ U: [Float],
            _ V: [Float],
            _ W: [Float],
            _ P: [[[TSWVector4]]],
            _ u: Float,
            _ v: Float,
            _ w: Float,
            _ target: TSWVector3,
        ) -> TSWVector3 {
            var result = target.value
            NURBSUtils.calcVolumePoint(
                p,
                q,
                r,
                U,
                V,
                W,
                P.map { $0.map { $0.map(\.value) } },
                u,
                v,
                w,
                &result,
            )
            target.value = result
            return TSWVector3(value: result)
        }
    }

    @objc(TSWGrannyKnot)
    public final class TSWGrannyKnot: TSWCurve3 {
        @objc public init() {
            super.init(curve: GrannyKnot())
        }
    }

    @objc(TSWHeartCurve)
    public final class TSWHeartCurve: TSWCurve3 {
        @objc public init() {
            super.init(curve: HeartCurve())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: HeartCurve(scale))
        }

        @objc public var scale: Float {
            get { (curve as! HeartCurve).scale }
            set { (curve as! HeartCurve).scale = newValue }
        }
    }

    @objc(TSWVivianiCurve)
    public final class TSWVivianiCurve: TSWCurve3 {
        @objc public init() {
            super.init(curve: VivianiCurve())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: VivianiCurve(scale))
        }

        @objc public var scale: Float {
            get { (curve as! VivianiCurve).scale }
            set { (curve as! VivianiCurve).scale = newValue }
        }
    }

    @objc(TSWKnotCurve)
    public final class TSWKnotCurve: TSWCurve3 {
        @objc public init() {
            super.init(curve: KnotCurve())
        }
    }

    @objc(TSWHelixCurve)
    public final class TSWHelixCurve: TSWCurve3 {
        @objc public init() {
            super.init(curve: HelixCurve())
        }
    }

    @objc(TSWTrefoilKnot)
    public final class TSWTrefoilKnot: TSWCurve3 {
        @objc public init() {
            super.init(curve: TrefoilKnot())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: TrefoilKnot(scale))
        }

        @objc public var scale: Float {
            get { (curve as! TrefoilKnot).scale }
            set { (curve as! TrefoilKnot).scale = newValue }
        }
    }

    @objc(TSWTorusKnot)
    public final class TSWTorusKnot: TSWCurve3 {
        @objc public init() {
            super.init(curve: TorusKnot())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: TorusKnot(scale))
        }

        @objc public var scale: Float {
            get { (curve as! TorusKnot).scale }
            set { (curve as! TorusKnot).scale = newValue }
        }
    }

    @objc(TSWCinquefoilKnot)
    public final class TSWCinquefoilKnot: TSWCurve3 {
        @objc public init() {
            super.init(curve: CinquefoilKnot())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: CinquefoilKnot(scale))
        }

        @objc public var scale: Float {
            get { (curve as! CinquefoilKnot).scale }
            set { (curve as! CinquefoilKnot).scale = newValue }
        }
    }

    @objc(TSWTrefoilPolynomialKnot)
    public final class TSWTrefoilPolynomialKnot: TSWCurve3 {
        @objc public init() {
            super.init(curve: TrefoilPolynomialKnot())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: TrefoilPolynomialKnot(scale))
        }

        @objc public var scale: Float {
            get { (curve as! TrefoilPolynomialKnot).scale }
            set { (curve as! TrefoilPolynomialKnot).scale = newValue }
        }
    }

    @objc(TSWFigureEightPolynomialKnot)
    public final class TSWFigureEightPolynomialKnot: TSWCurve3 {
        @objc public init() {
            super.init(curve: FigureEightPolynomialKnot())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: FigureEightPolynomialKnot(scale))
        }

        @objc public var scale: Float {
            get { (curve as! FigureEightPolynomialKnot).scale }
            set { (curve as! FigureEightPolynomialKnot).scale = newValue }
        }
    }

    @objc(TSWDecoratedTorusKnot4a)
    public final class TSWDecoratedTorusKnot4a: TSWCurve3 {
        @objc public init() {
            super.init(curve: DecoratedTorusKnot4a())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: DecoratedTorusKnot4a(scale))
        }

        @objc public var scale: Float {
            get { (curve as! DecoratedTorusKnot4a).scale }
            set { (curve as! DecoratedTorusKnot4a).scale = newValue }
        }
    }

    @objc(TSWDecoratedTorusKnot4b)
    public final class TSWDecoratedTorusKnot4b: TSWCurve3 {
        @objc public init() {
            super.init(curve: DecoratedTorusKnot4b())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: DecoratedTorusKnot4b(scale))
        }

        @objc public var scale: Float {
            get { (curve as! DecoratedTorusKnot4b).scale }
            set { (curve as! DecoratedTorusKnot4b).scale = newValue }
        }
    }

    @objc(TSWDecoratedTorusKnot5a)
    public final class TSWDecoratedTorusKnot5a: TSWCurve3 {
        @objc public init() {
            super.init(curve: DecoratedTorusKnot5a())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: DecoratedTorusKnot5a(scale))
        }

        @objc public var scale: Float {
            get { (curve as! DecoratedTorusKnot5a).scale }
            set { (curve as! DecoratedTorusKnot5a).scale = newValue }
        }
    }

    @objc(TSWDecoratedTorusKnot5c)
    public final class TSWDecoratedTorusKnot5c: TSWCurve3 {
        @objc public init() {
            super.init(curve: DecoratedTorusKnot5c())
        }

        @objc(initWithScale:)
        public init(scale: Float) {
            super.init(curve: DecoratedTorusKnot5c(scale))
        }

        @objc public var scale: Float {
            get { (curve as! DecoratedTorusKnot5c).scale }
            set { (curve as! DecoratedTorusKnot5c).scale = newValue }
        }
    }
#endif
