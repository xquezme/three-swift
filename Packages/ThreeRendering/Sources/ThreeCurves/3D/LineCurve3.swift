import CoreGraphics
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A curve representing a 3D line segment.
@ThreeFlag("isLineCurve3")
open class LineCurve3: Curve<Vector3> {
    /// The start point.
    public var v1: Vector3 = Vector3()

    /// The end point.
    public var v2: Vector3 = Vector3()

    public required init() {
        super.init()
        type = .lineCurve3
    }

    public convenience init(
        _ v1: Vector3 = Vector3(),
        _ v2: Vector3 = Vector3(),
    ) {
        self.init()
        self.v1 = v1
        self.v2 = v2
    }

    /// Returns a point on the line.
    public override func getPoint(_ t: Float) -> Vector3 {
        if t == 1 {
            return v2.clone()
        }
        var point = v2.clone()
        _ = point.sub(v1)
        _ = point.multiplyScalar(t)
        _ = point.add(v1)
        return point
    }

    /// Returns a point on the line at the arc-length parameter `u`.
    public override func getPointAt(_ u: Float) -> Vector3 {
        getPoint(u)
    }

    /// Returns the unit tangent of the line.
    public override func getTangent(_ t: Float) -> Vector3 {
        var tangent = v2.clone()
        _ = tangent.sub(v1)
        _ = tangent.normalize()
        return tangent
    }

    /// Returns the unit tangent of the line at `u`.
    public override func getTangentAt(_ u: Float) -> Vector3 {
        getTangent(u)
    }

    @discardableResult
    public override func copy(_ source: Curve<Vector3>) -> Self {
        super.copy(source)
        if let source = source as? LineCurve3 {
            v1.copy(source.v1)
            v2.copy(source.v2)
        }
        return self
    }

    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["v1"] = v1.toArray()
        data["v2"] = v2.toArray()
        return data
    }

    @discardableResult
    public override func fromJSON(_ json: [String: Any]) -> Self {
        super.fromJSON(json)
        if let value = CurveJSON.vector3(json["v1"]) { v1 = value }
        if let value = CurveJSON.vector3(json["v2"]) { v2 = value }
        return self
    }
}
