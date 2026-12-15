import Foundation
import Synchronization

@_spi(ThreeSwiftInternal) public final class IDCounter: Sendable {
    private let value: Mutex<Int>

    @_spi(ThreeSwiftInternal) public init(_ start: Int = 0) {
        value = Mutex(start)
    }

    @_spi(ThreeSwiftInternal) public func next() -> Int {
        value.withLock { current in
            let id = current
            current += 1
            return id
        }
    }
}
@_spi(ThreeSwiftInternal) public enum IDCounters: Sendable {
    @_spi(ThreeSwiftInternal) public static let object3D = IDCounter()
    @_spi(ThreeSwiftInternal) public static let bufferAttribute = IDCounter()
    @_spi(ThreeSwiftInternal) public static let uniformsGroup = IDCounter()
    @_spi(ThreeSwiftInternal) public static let material = IDCounter()
    @_spi(ThreeSwiftInternal) public static let texture = IDCounter()
    @_spi(ThreeSwiftInternal) public static let textureSource = IDCounter()
    @_spi(ThreeSwiftInternal) public static let geometry = IDCounter()
    @_spi(ThreeSwiftInternal) public static let nodeCache = IDCounter()
    @_spi(ThreeSwiftInternal) public static let node = IDCounter()
    @_spi(ThreeSwiftInternal) public static let nodeProgram = IDCounter()
    @_spi(ThreeSwiftInternal) public static let clippingContext = IDCounter()
}
