import Foundation

extension Array where Element == Float {
    mutating func ensureSize(_ size: Int) {
        if count < size {
            append(contentsOf: repeatElement(0, count: size - count))
        }
    }
}

func animationSign(_ value: Float) -> Float {
    if value > 0 { return 1 }
    if value < 0 { return -1 }
    return 0
}
