import Foundation
import Synchronization

@MainActor
final class IDCounter {
    private let value: Mutex<Int>

    init(_ start: Int = 0) {
        value = Mutex(start)
    }

    func next() -> Int {
        value.withLock { current in
            let id = current
            current += 1
            return id
        }
    }
}

@MainActor
enum IDCounters {
    static let object3D = IDCounter()
    static let bufferAttribute = IDCounter()
    static let uniformsGroup = IDCounter()
}
