import Foundation

/// A rectangle in Float32 coordinates with an origin at the top-left corner.
///
/// ```js
/// // Three.js uses plain objects or vector values for rectangle geometry.
/// ```
///
/// ```swift
/// let rect = Rect2(x: 0, y: 0, width: 320, height: 240)
/// ```
public struct Rect2: Sendable, Equatable, Hashable {
    /// The horizontal coordinate of the left edge.
    public var x: Float
    /// The vertical coordinate of the top edge.
    public var y: Float
    /// The width of the rectangle.
    public var width: Float
    /// The height of the rectangle.
    public var height: Float

    /// Creates an empty rectangle at the origin.
    public init() {
        self.x = 0
        self.y = 0
        self.width = 0
        self.height = 0
    }

    /// Creates a rectangle with the given origin and size.
    public init(x: Float, y: Float, width: Float, height: Float) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// Creates a rectangle with the given left, top, width, and height values.
    public init(left: Float, top: Float, width: Float, height: Float) {
        self.x = left
        self.y = top
        self.width = width
        self.height = height
    }

    /// The horizontal coordinate of the left edge.
    public var left: Float {
        get { x }
        set { x = newValue }
    }

    /// The vertical coordinate of the top edge.
    public var top: Float {
        get { y }
        set { y = newValue }
    }

    /// The horizontal coordinate of the right edge.
    public var right: Float {
        get { x + width }
        set { width = newValue - x }
    }

    /// The vertical coordinate of the bottom edge.
    public var bottom: Float {
        get { y + height }
        set { height = newValue - y }
    }

    /// The smallest horizontal coordinate.
    public var minX: Float { x }
    /// The smallest vertical coordinate.
    public var minY: Float { y }
    /// The largest horizontal coordinate.
    public var maxX: Float { x + width }
    /// The largest vertical coordinate.
    public var maxY: Float { y + height }
}
