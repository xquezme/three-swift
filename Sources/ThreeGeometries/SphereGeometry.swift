import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a sphere.
///
/// ```js
/// const geometry = new THREE.SphereGeometry( 15, 32, 16 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const sphere = new THREE.Mesh( geometry, material );
/// scene.add( sphere );
/// ```
///
/// ```swift
/// let geometry = SphereGeometry(15, 32, 16)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isSphereGeometry")
public final class SphereGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    public struct Parameters: Sendable, Equatable {
        public var radius: Float
        public var widthSegments: Float
        public var heightSegments: Float
        public var phiStart: Float
        public var phiLength: Float
        public var thetaStart: Float
        public var thetaLength: Float

        public init(
            radius: Float = 1,
            widthSegments: Float = 32,
            heightSegments: Float = 16,
            phiStart: Float = 0,
            phiLength: Float = .pi * 2,
            thetaStart: Float = 0,
            thetaLength: Float = .pi
        ) {
            self.radius = radius
            self.widthSegments = widthSegments
            self.heightSegments = heightSegments
            self.phiStart = phiStart
            self.phiLength = phiLength
            self.thetaStart = thetaStart
            self.thetaLength = thetaLength
        }
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: Float = 1,
        _ widthSegments: Float = 32,
        _ heightSegments: Float = 16,
        _ phiStart: Float = 0,
        _ phiLength: Float = .pi * 2,
        _ thetaStart: Float = 0,
        _ thetaLength: Float = .pi
    ) {
        parameters = Parameters(
            radius: radius,
            widthSegments: widthSegments,
            heightSegments: heightSegments,
            phiStart: phiStart,
            phiLength: phiLength,
            thetaStart: thetaStart,
            thetaLength: thetaLength
        )
        super.init()
        type = "SphereGeometry"

        let widthCount = Swift.max(3, Int(floor(widthSegments)))
        let heightCount = Swift.max(2, Int(floor(heightSegments)))
        let thetaEnd = Swift.min(thetaStart + thetaLength, .pi)

        var index = 0
        var grid: [[Int]] = []

        var vertex = Vector3()
        var normal = Vector3()

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        for iy in 0...heightCount {
            var verticesRow: [Int] = []
            let v = Float(iy) / Float(heightCount)
            let theta = thetaStart + v * thetaLength

            let y = radius * cos(theta)
            let ringRadius = sqrt(radius * radius - y * y)

            var uOffset: Float = 0
            if iy == 0 && thetaStart == 0 {
                uOffset = 0.5 / Float(widthCount)
            } else if iy == heightCount && thetaEnd == .pi {
                uOffset = -0.5 / Float(widthCount)
            }

            for ix in 0...widthCount {
                let u = Float(ix) / Float(widthCount)
                let phi = phiStart + u * phiLength

                vertex.x = -ringRadius * cos(phi)
                vertex.y = y
                vertex.z = ringRadius * sin(phi)

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normal.copy(vertex)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(u + uOffset)
                uvs.append(1 - v)

                verticesRow.append(index)
                index += 1
            }
            grid.append(verticesRow)
        }

        for iy in 0..<heightCount {
            for ix in 0..<widthCount {
                let a = grid[iy][ix + 1]
                let b = grid[iy][ix]
                let c = grid[iy + 1][ix]
                let d = grid[iy + 1][ix + 1]

                if iy != 0 || thetaStart > 0 {
                    indices.append(a)
                    indices.append(b)
                    indices.append(d)
                }
                if iy != heightCount - 1 || thetaEnd < .pi {
                    indices.append(b)
                    indices.append(c)
                    indices.append(d)
                }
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
        if let source = source as? SphereGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> SphereGeometry {
        let cloned = SphereGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "widthSegments": parameters.widthSegments,
            "heightSegments": parameters.heightSegments,
            "phiStart": parameters.phiStart,
            "phiLength": parameters.phiLength,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
