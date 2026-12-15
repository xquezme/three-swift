#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCurves
    import ThreeCore
    import ThreeMath

    @objc(TSWCurve3)
    public class TSWCurve3: NSObject {
        let curve: Curve<Vector3>
        init(curve: Curve<Vector3>) {
            self.curve = curve
            super.init()
        }
        public override convenience init() {
            self.init(curve: Curve<Vector3>())
        }
        @objc public var type: String { curve.type.rawValue }
        @objc public var arcLengthDivisions: Int {
            get { curve.arcLengthDivisions }
            set { curve.arcLengthDivisions = newValue }
        }
        @objc public func getPoint(_ t: Float) -> TSWVector3 { TSWVector3(value: curve.getPoint(t)) }
        @objc public func getPointAt(_ u: Float) -> TSWVector3 { TSWVector3(value: curve.getPointAt(u)) }
        @objc public func getTangent(_ t: Float) -> TSWVector3 { TSWVector3(value: curve.getTangent(t)) }
        @objc(getPointsWithDivisions:) public func getPoints(divisions: Int) -> [TSWVector3] {
            curve.getPoints(divisions).map(TSWVector3.init(value:))
        }
        @objc public func getLength() -> Float { curve.getLength() }
    }

    @objc(TSWCurve2)
    public class TSWCurve2: NSObject {
        let curve: Curve<Vector2>
        init(curve: Curve<Vector2>) {
            self.curve = curve
            super.init()
        }
        public override convenience init() {
            self.init(curve: Curve<Vector2>())
        }
        @objc public var type: String { curve.type.rawValue }
        @objc public func getPoint(_ t: Float) -> TSWVector2 { TSWVector2(value: curve.getPoint(t)) }
        @objc public func getPointAt(_ u: Float) -> TSWVector2 { TSWVector2(value: curve.getPointAt(u)) }
        @objc(getPointsWithDivisions:) public func getPoints(divisions: Int) -> [TSWVector2] {
            curve.getPoints(divisions).map(TSWVector2.init(value:))
        }
        @objc public func getLength() -> Float { curve.getLength() }
    }

    @objc(TSWLineCurve3)
    public final class TSWLineCurve3: TSWCurve3 {
        @objc(initWithV1:v2:) public convenience init(v1: TSWVector3, v2: TSWVector3) {
            self.init(curve: LineCurve3(v1.value, v2.value))
        }
        @objc public var v1: TSWVector3 {
            get { TSWVector3(value: (curve as! LineCurve3).v1) }
            set { (curve as! LineCurve3).v1.copy(newValue.value) }
        }
        @objc public var v2: TSWVector3 {
            get { TSWVector3(value: (curve as! LineCurve3).v2) }
            set { (curve as! LineCurve3).v2.copy(newValue.value) }
        }
    }

    @objc(TSWLineCurve)
    public final class TSWLineCurve: TSWCurve2 {
        @objc(initWithV1:v2:) public convenience init(v1: TSWVector2, v2: TSWVector2) {
            self.init(curve: LineCurve(v1.value, v2.value))
        }
        @objc public var v1: TSWVector2 {
            get { TSWVector2(value: (curve as! LineCurve).v1) }
            set { (curve as! LineCurve).v1.copy(newValue.value) }
        }
        @objc public var v2: TSWVector2 {
            get { TSWVector2(value: (curve as! LineCurve).v2) }
            set { (curve as! LineCurve).v2.copy(newValue.value) }
        }
    }

    @objc(TSWQuadraticBezierCurve3)
    public final class TSWQuadraticBezierCurve3: TSWCurve3 {
        @objc(initWithV0:v1:v2:) public convenience init(v0: TSWVector3, v1: TSWVector3, v2: TSWVector3) {
            self.init(curve: QuadraticBezierCurve3(v0.value, v1.value, v2.value))
        }
    }

    @objc(TSWQuadraticBezierCurve)
    public final class TSWQuadraticBezierCurve: TSWCurve2 {
        @objc(initWithV0:v1:v2:) public convenience init(v0: TSWVector2, v1: TSWVector2, v2: TSWVector2) {
            self.init(curve: QuadraticBezierCurve(v0.value, v1.value, v2.value))
        }
    }

    @objc(TSWCubicBezierCurve3)
    public final class TSWCubicBezierCurve3: TSWCurve3 {
        @objc(initWithV0:v1:v2:v3:) public convenience init(
            v0: TSWVector3,
            v1: TSWVector3,
            v2: TSWVector3,
            v3: TSWVector3,
        ) {
            self.init(curve: CubicBezierCurve3(v0.value, v1.value, v2.value, v3.value))
        }
    }

    @objc(TSWCubicBezierCurve)
    public final class TSWCubicBezierCurve: TSWCurve2 {
        @objc(initWithV0:v1:v2:v3:) public convenience init(
            v0: TSWVector2,
            v1: TSWVector2,
            v2: TSWVector2,
            v3: TSWVector2,
        ) {
            self.init(curve: CubicBezierCurve(v0.value, v1.value, v2.value, v3.value))
        }
    }

    @objc(TSWCatmullRomCurve3)
    public final class TSWCatmullRomCurve3: TSWCurve3 {
        @objc(initWithPoints:closed:)
        public convenience init(points: [TSWVector3], closed: Bool) {
            self.init(curve: CatmullRomCurve3(points.map(\.value), closed))
        }
        @objc public var closed: Bool {
            get { (curve as! CatmullRomCurve3).closed }
            set { (curve as! CatmullRomCurve3).closed = newValue }
        }
        @objc public var tension: Float {
            get { (curve as! CatmullRomCurve3).tension }
            set { (curve as! CatmullRomCurve3).tension = newValue }
        }
    }

    @objc(TSWEllipseCurve)
    public final class TSWEllipseCurve: TSWCurve2 {
        @objc(initWithXRadius:yRadius:startAngle:endAngle:clockwise:rotation:)
        public convenience init(
            xRadius: Float,
            yRadius: Float,
            startAngle: Float,
            endAngle: Float,
            clockwise: Bool,
            rotation: Float,
        ) {
            self.init(curve: EllipseCurve(0, 0, xRadius, yRadius, startAngle, endAngle, clockwise, rotation))
        }
        @objc public var xRadius: Float { (curve as! EllipseCurve).xRadius }
        @objc public var yRadius: Float { (curve as! EllipseCurve).yRadius }
    }

    @objc(TSWArcCurve)
    public final class TSWArcCurve: TSWCurve2 {
        @objc(initWithRadius:startAngle:endAngle:clockwise:)
        public convenience init(radius: Float, startAngle: Float, endAngle: Float, clockwise: Bool) {
            self.init(curve: ArcCurve(0, 0, radius, radius, startAngle, endAngle, clockwise))
        }
    }

    @objc(TSWSplineCurve)
    public final class TSWSplineCurve: TSWCurve2 {
        @objc(initWithPoints:) public convenience init(points: [TSWVector2]) {
            self.init(curve: SplineCurve(points.map(\.value)))
        }
    }
#endif
