import ThreeControls
import ThreeCore
import ThreeMath

@MainActor
final class TestControlsHost: ControlsHost {
    var bounds: ControlsRect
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
        height: Float = 600
    ) {
        bounds = ControlsRect(left: left, top: top, width: width, height: height)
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

func closeTo(_ value: Float, _ expected: Float, tolerance: Float = 0.0001) -> Bool {
    abs(value - expected) <= tolerance * max(1, abs(value), abs(expected))
}

func closeTo(_ value: Vector3, _ expected: Vector3, tolerance: Float = 0.0001) -> Bool {
    closeTo(value.x, expected.x, tolerance: tolerance)
        && closeTo(value.y, expected.y, tolerance: tolerance)
        && closeTo(value.z, expected.z, tolerance: tolerance)
}
