import CoreGraphics
import Foundation
import ThreeMacros

/// A rectangle packed into a near-square container.
@ThreeMemberwiseInit
public struct PotpackBox: Sendable, Equatable {
    /// The rectangle width.
    public var w: Float
    /// The rectangle height.
    public var h: Float
    /// The packed rectangle x coordinate.
    @ThreeInit(default: 0)
    public var x: Float
    /// The packed rectangle y coordinate.
    @ThreeInit(default: 0)
    public var y: Float
}

/// The dimensions and fill ratio of a packed container.
@ThreeMemberwiseInit
public struct PotpackResult: Sendable, Equatable {
    /// The container width.
    public var width: Float
    /// The container height.
    public var height: Float
    /// The fraction of container area covered by boxes.
    public var fill: Float
}

private struct PotpackSpace: Sendable {
    var x: Float
    var y: Float
    var w: Float
    var h: Float
}

/// Packs 2D rectangles into a near-square container.
///
/// Based on the potpack algorithm by Mapbox under the ISC license.
extension Array where Element == PotpackBox {
    /// Packs these 2D rectangles into a near-square container.
    public mutating func potpack() -> PotpackResult {
        var area: Double = 0
        var maxWidth: Float = 0
        for box in self {
            area += Double(box.w) * Double(box.h)
            maxWidth = Swift.max(maxWidth, box.w)
        }
        self.sort { $0.h > $1.h }
        let startWidthValue = Swift.max(Foundation.ceil(Foundation.sqrt(area / 0.95)), Double(maxWidth))
        let startWidth = Float(startWidthValue)
        var spaces = [PotpackSpace(x: 0, y: 0, w: startWidth, h: .infinity)]
        var width: Float = 0
        var height: Float = 0

        for index in self.indices {
            for spaceIndex in stride(from: spaces.count - 1, through: 0, by: -1) {
                var space = spaces[spaceIndex]
                if self[index].w > space.w || self[index].h > space.h {
                    continue
                }
                self[index].x = space.x
                self[index].y = space.y
                height = Swift.max(height, self[index].y + self[index].h)
                width = Swift.max(width, self[index].x + self[index].w)
                if self[index].w == space.w && self[index].h == space.h {
                    let last = spaces.removeLast()
                    if spaceIndex < spaces.count {
                        spaces[spaceIndex] = last
                    }
                } else if self[index].h == space.h {
                    space.x += self[index].w
                    space.w -= self[index].w
                    spaces[spaceIndex] = space
                } else if self[index].w == space.w {
                    space.y += self[index].h
                    space.h -= self[index].h
                    spaces[spaceIndex] = space
                } else {
                    spaces.append(
                        PotpackSpace(
                            x: space.x + self[index].w,
                            y: space.y,
                            w: space.w - self[index].w,
                            h: self[index].h,
                        )
                    )
                    space.y += self[index].h
                    space.h -= self[index].h
                    spaces[spaceIndex] = space
                }
                break
            }
        }
        let containerArea = width * height
        let fill = containerArea > 0 ? Float(area / Double(containerArea)) : 0
        return PotpackResult(width: width, height: height, fill: fill)
    }
}
