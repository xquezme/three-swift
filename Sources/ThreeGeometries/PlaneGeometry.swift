import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a plane.
///
/// ```js
/// const geometry = new THREE.PlaneGeometry( 1, 1 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00, side: THREE.DoubleSide } );
/// const plane = new THREE.Mesh( geometry, material );
/// scene.add( plane );
/// ```
///
/// ```swift
/// let geometry = PlaneGeometry(1, 1)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isPlaneGeometry")
public final class PlaneGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    public struct Parameters: Sendable, Equatable {
        public var width: Float
        public var height: Float
        public var widthSegments: Float
        public var heightSegments: Float

        public init(width: Float = 1, height: Float = 1, widthSegments: Float = 1, heightSegments: Float = 1) {
            self.width = width
            self.height = height
            self.widthSegments = widthSegments
            self.heightSegments = heightSegments
        }
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(_ width: Float = 1, _ height: Float = 1, _ widthSegments: Float = 1, _ heightSegments: Float = 1) {
        parameters = Parameters(
            width: width,
            height: height,
            widthSegments: widthSegments,
            heightSegments: heightSegments
        )
        super.init()
        type = "PlaneGeometry"

        let widthHalf = width / 2
        let heightHalf = height / 2

        let gridX = Int(floor(widthSegments))
        let gridY = Int(floor(heightSegments))
        let gridX1 = gridX + 1
        let gridY1 = gridY + 1

        let segmentWidth = width / Float(gridX)
        let segmentHeight = height / Float(gridY)

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        for iy in 0..<gridY1 {
            let y = Float(iy) * segmentHeight - heightHalf
            for ix in 0..<gridX1 {
                let x = Float(ix) * segmentWidth - widthHalf
                vertices.append(x)
                vertices.append(-y)
                vertices.append(0)

                normals.append(0)
                normals.append(0)
                normals.append(1)

                uvs.append(Float(ix) / Float(gridX))
                uvs.append(1 - Float(iy) / Float(gridY))
            }
        }

        for iy in 0..<gridY {
            for ix in 0..<gridX {
                let a = ix + gridX1 * iy
                let b = ix + gridX1 * (iy + 1)
                let c = (ix + 1) + gridX1 * (iy + 1)
                let d = (ix + 1) + gridX1 * iy

                indices.append(a)
                indices.append(b)
                indices.append(d)
                indices.append(b)
                indices.append(c)
                indices.append(d)
            }
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? PlaneGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> PlaneGeometry {
        let cloned = PlaneGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "width": parameters.width,
            "height": parameters.height,
            "widthSegments": parameters.widthSegments,
            "heightSegments": parameters.heightSegments,
        ]
    }
}
