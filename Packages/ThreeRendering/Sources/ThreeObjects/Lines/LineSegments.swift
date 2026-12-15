import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath

/// A series of lines drawn between pairs of vertices.
///
/// ```js
/// const geometry = new THREE.BufferGeometry().setFromPoints( points );
/// const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
/// const segments = new THREE.LineSegments( geometry, material );
/// ```
///
/// ```swift
/// let geometry = BufferGeometry().setFromPoints(points)
/// let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
/// let segments = LineSegments(geometry, material)
/// ```
@ThreeFlag("isLineSegments")
open class LineSegments: Line {
    public required init() {
        super.init()
        type = .lineSegments
    }

    @discardableResult
    public override func computeLineDistances() -> Self {
        if geometry.index == nil,
            let positionAttribute = (geometry).readableGeometryAttribute(.position)
        {
            let count = positionAttribute.count
            var lineDistances = [Float](repeating: 0, count: count)
            var start = Vector3()
            var end = Vector3()
            var i = 0
            while i + 1 < count {
                start.fromBufferAttribute(positionAttribute, i)
                end.fromBufferAttribute(positionAttribute, i + 1)
                lineDistances[i] = i == 0 ? 0 : lineDistances[i - 1]
                lineDistances[i + 1] = lineDistances[i] + start.distanceTo(end)
                i += 2
            }
            geometry.setAttribute(
                .lineDistance,
                Float32BufferAttribute(lineDistances, 1),
            )
        }
        return self
    }
}
