import CoreGraphics
import ThreeControls
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

final class TestControlsHost: ControlsHost {
    var bounds: Rect2
    var cursor: String = "auto"
    var capturedPointers: [Int] = []
    var releasedPointers: [Int] = []
    var pointerLockRequests: [Bool] = []
    var exitPointerLockCalls = 0
    var isPointerLocked: Bool = false

    init(
        left: Float = 0,
        top: Float = 0,
        width: Float = 800,
        height: Float = 600,
    ) {
        bounds = Rect2(left: left, top: top, width: width, height: height)
    }

    func setCursor(_ cursor: String) {
        self.cursor = cursor
    }

    func setPointerCapture(_ pointerId: Int) {
        capturedPointers.append(pointerId)
    }

    func releasePointerCapture(_ pointerId: Int) {
        releasedPointers.append(pointerId)
    }

    func requestPointerLock(unadjustedMovement: Bool) {
        pointerLockRequests.append(unadjustedMovement)
        isPointerLocked = true
    }

    func exitPointerLock() {
        exitPointerLockCalls += 1
        isPointerLocked = false
    }
}
enum ControlsTestSupportSupport {
    static func closeTo(_ value: Float, _ expected: Float, tolerance: Float = 0.0001) -> Bool {
        abs(value - expected) <= tolerance * max(1, abs(value), abs(expected))
    }

    static func closeTo(_ value: Vector3, _ expected: Vector3, tolerance: Float = 0.0001) -> Bool {
        ControlsTestSupportSupport.closeTo(value.x, expected.x, tolerance: tolerance)
            && ControlsTestSupportSupport.closeTo(value.y, expected.y, tolerance: tolerance)
            && ControlsTestSupportSupport.closeTo(value.z, expected.z, tolerance: tolerance)
    }
}
