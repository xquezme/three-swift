import Foundation
import ThreeMacros
import ThreeMath

/// A curve representing an ellipse.
///
/// ```js
/// const curve = new THREE.EllipseCurve(
/// 	0, 0,
/// 	10, 10,
/// 	0, 2 * Math.PI,
/// 	false,
/// 	0
/// );
///
/// const points = curve.getPoints( 50 );
/// ```
///
/// ```swift
/// let curve = EllipseCurve(
///     0, 0,
///     10, 10,
///     0, 2 * Float.pi,
///     false,
///     0
/// )
///
/// let points = curve.getPoints(50)
/// ```
@MainActor
@ThreeFlag("isEllipseCurve")
open class EllipseCurve: Curve<Vector2> {
    /// The X center of the ellipse.
    public var aX: Float = 0

    /// The Y center of the ellipse.
    public var aY: Float = 0

    /// The radius of the ellipse in the x direction.
    public var xRadius: Float = 1

    /// The radius of the ellipse in the y direction.
    public var yRadius: Float = 1

    /// The start angle of the curve in radians, measured from the positive X axis.
    public var aStartAngle: Float = 0

    /// The end angle of the curve in radians, measured from the positive X axis.
    public var aEndAngle: Float = Float.pi * 2

    /// Whether the ellipse is drawn clockwise.
    public var aClockwise: Bool = false

    /// The rotation angle of the ellipse in radians, counterclockwise from the positive X axis.
    public var aRotation: Float = 0

    public required init() {
        super.init()
        type = "EllipseCurve"
    }

    public convenience init(
        _ aX: Float = 0,
        _ aY: Float = 0,
        _ xRadius: Float = 1,
        _ yRadius: Float = 1,
        _ aStartAngle: Float = 0,
        _ aEndAngle: Float = Float.pi * 2,
        _ aClockwise: Bool = false,
        _ aRotation: Float = 0
    ) {
        self.init()
        self.aX = aX
        self.aY = aY
        self.xRadius = xRadius
        self.yRadius = yRadius
        self.aStartAngle = aStartAngle
        self.aEndAngle = aEndAngle
        self.aClockwise = aClockwise
        self.aRotation = aRotation
    }

    /// Returns a point on the ellipse.
    public override func getPoint(_ t: Float) -> Vector2 {
        let twoPi = Float.pi * 2
        var deltaAngle = aEndAngle - aStartAngle
        let samePoints = abs(deltaAngle) < Float.ulpOfOne

        while deltaAngle < 0 { deltaAngle += twoPi }
        while deltaAngle > twoPi { deltaAngle -= twoPi }

        if deltaAngle < Float.ulpOfOne {
            if samePoints {
                deltaAngle = 0
            } else {
                deltaAngle = twoPi
            }
        }

        if aClockwise && !samePoints {
            if deltaAngle == twoPi {
                deltaAngle = -twoPi
            } else {
                deltaAngle = deltaAngle - twoPi
            }
        }

        let angle = aStartAngle + t * deltaAngle
        var x = aX + xRadius * cos(angle)
        var y = aY + yRadius * sin(angle)

        if aRotation != 0 {
            let cosRotation = cos(aRotation)
            let sinRotation = sin(aRotation)
            let tx = x - aX
            let ty = y - aY
            x = tx * cosRotation - ty * sinRotation + aX
            y = tx * sinRotation + ty * cosRotation + aY
        }

        return Vector2(x, y)
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector2>) -> Self {
        super.copy(source)
        if let source = source as? EllipseCurve {
            aX = source.aX
            aY = source.aY
            xRadius = source.xRadius
            yRadius = source.yRadius
            aStartAngle = source.aStartAngle
            aEndAngle = source.aEndAngle
            aClockwise = source.aClockwise
            aRotation = source.aRotation
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["aX"] = aX
        data["aY"] = aY
        data["xRadius"] = xRadius
        data["yRadius"] = yRadius
        data["aStartAngle"] = aStartAngle
        data["aEndAngle"] = aEndAngle
        data["aClockwise"] = aClockwise
        data["aRotation"] = aRotation
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.float(json["aX"]) { aX = value }
        if let value = CurveJSON.float(json["aY"]) { aY = value }
        if let value = CurveJSON.float(json["xRadius"]) { xRadius = value }
        if let value = CurveJSON.float(json["yRadius"]) { yRadius = value }
        if let value = CurveJSON.float(json["aStartAngle"]) { aStartAngle = value }
        if let value = CurveJSON.float(json["aEndAngle"]) { aEndAngle = value }
        if let value = CurveJSON.bool(json["aClockwise"]) { aClockwise = value }
        if let value = CurveJSON.float(json["aRotation"]) { aRotation = value }
        return self
    }
}
