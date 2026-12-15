import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros

/// A geometry made of the wireframe edges of a box, useful with line materials.
///
/// ```js
/// const geometry = new BoxLineGeometry( 1, 1, 1, 2, 2, 2 );
/// const mesh = new THREE.LineSegments( geometry, material );
/// ```
///
/// ```swift
/// let geometry = BoxLineGeometry(1, 1, 1, 2, 2, 2)
/// let mesh = LineSegments(geometry, material)
/// ```
@ThreeFlag("isBoxLineGeometry")
open class BoxLineGeometry: BufferGeometry {
    public override init() {
        super.init()
        configure(1, 1, 1, 1, 1, 1)
    }

    public convenience init(
        _ width: Float = 1,
        _ height: Float = 1,
        _ depth: Float = 1,
        _ widthSegments: Int = 1,
        _ heightSegments: Int = 1,
        _ depthSegments: Int = 1,
    ) {
        self.init()
        configure(width, height, depth, widthSegments, heightSegments, depthSegments)
    }

    private func configure(
        _ width: Float,
        _ height: Float,
        _ depth: Float,
        _ widthSegments: Int,
        _ heightSegments: Int,
        _ depthSegments: Int,
    ) {
        let widthSegments = Swift.max(1, widthSegments)
        let heightSegments = Swift.max(1, heightSegments)
        let depthSegments = Swift.max(1, depthSegments)
        let widthHalf = width / 2
        let heightHalf = height / 2
        let depthHalf = depth / 2
        let segmentWidth = width / Float(widthSegments)
        let segmentHeight = height / Float(heightSegments)
        let segmentDepth = depth / Float(depthSegments)
        var vertices: [Float] = []
        var x = -widthHalf
        var y = -heightHalf
        var z = -depthHalf
        for _ in 0...widthSegments {
            vertices.append(contentsOf: [
                x, -heightHalf, -depthHalf, x, heightHalf, -depthHalf,
                x, heightHalf, -depthHalf, x, heightHalf, depthHalf,
                x, heightHalf, depthHalf, x, -heightHalf, depthHalf,
                x, -heightHalf, depthHalf, x, -heightHalf, -depthHalf,
            ])
            x += segmentWidth
        }
        for _ in 0...heightSegments {
            vertices.append(contentsOf: [
                -widthHalf, y, -depthHalf, widthHalf, y, -depthHalf,
                widthHalf, y, -depthHalf, widthHalf, y, depthHalf,
                widthHalf, y, depthHalf, -widthHalf, y, depthHalf,
                -widthHalf, y, depthHalf, -widthHalf, y, -depthHalf,
            ])
            y += segmentHeight
        }
        for _ in 0...depthSegments {
            vertices.append(contentsOf: [
                -widthHalf, -heightHalf, z, -widthHalf, heightHalf, z,
                -widthHalf, heightHalf, z, widthHalf, heightHalf, z,
                widthHalf, heightHalf, z, widthHalf, -heightHalf, z,
                widthHalf, -heightHalf, z, -widthHalf, -heightHalf, z,
            ])
            z += segmentDepth
        }
        setAttribute(.position, Float32BufferAttribute(vertices, 3))
    }
}
