import CoreGraphics
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A curve representing a circular arc.
@ThreeFlag("isArcCurve")
open class ArcCurve: EllipseCurve {
    public required init() {
        super.init()
        type = .arcCurve
    }

    public convenience init(
        _ aX: Float = 0,
        _ aY: Float = 0,
        _ aRadius: Float = 1,
        _ aStartAngle: Float = 0,
        _ aEndAngle: Float = Float.pi * 2,
        _ aClockwise: Bool = false,
    ) {
        self.init()
        self.aX = aX
        self.aY = aY
        xRadius = aRadius
        yRadius = aRadius
        self.aStartAngle = aStartAngle
        self.aEndAngle = aEndAngle
        self.aClockwise = aClockwise
        aRotation = 0
    }
}
