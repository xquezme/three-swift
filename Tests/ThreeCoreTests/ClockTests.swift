import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@MainActor
@Suite("Clock")
struct ClockTests {
    @Test("Instancing")
    func instancing() {
        let object = Clock()
        #expect(object.autoStart)
        #expect(object.running == false)

        let objectAll = Clock(false)
        #expect(objectAll.autoStart == false)
    }

    @Test("clock with performance")
    func clockWithPerformance() {
        var time: Float = 0
        let clock = Clock(false) { time }

        clock.start()

        time += 123
        TestSupportSupport.expectClose(clock.getElapsedTime(), 0.123, tolerance: 1e-4)

        time += 100
        TestSupportSupport.expectClose(clock.getElapsedTime(), 0.223, tolerance: 1e-4)

        clock.stop()

        time += 1000
        TestSupportSupport.expectClose(clock.getElapsedTime(), 0.223, tolerance: 1e-4)
    }

    @Test("autoStart")
    func autoStart() {
        var time: Float = 500
        let clock = Clock(true) { time }

        #expect(clock.getDelta() == 0)
        #expect(clock.running)
        #expect(clock.startTime == 500)

        time += 250
        TestSupportSupport.expectClose(clock.getDelta(), 0.25, tolerance: 1e-4)
    }

    @Test("stop disables autoStart")
    func stopDisablesAutoStart() {
        var time: Float = 0
        let clock = Clock(true) { time }
        _ = clock.getDelta()
        time += 100
        clock.stop()
        #expect(!clock.autoStart)
        #expect(!clock.running)
        TestSupportSupport.expectClose(clock.elapsedTime, 0.1, tolerance: 1e-4)
    }
}
