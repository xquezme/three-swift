import CoreGraphics
import Foundation

extension Float {
    func animationSign() -> Float {
        if self > 0 { return 1 }
        if self < 0 { return -1 }
        return 0
    }
}
