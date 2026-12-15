import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a capsule.
///
/// ```js
/// const geometry = new THREE.CapsuleGeometry( 1, 1, 4, 8, 1 );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// const capsule = new THREE.Mesh( geometry, material );
/// scene.add( capsule );
/// ```
///
/// ```swift
/// let geometry = CapsuleGeometry(1, 1, 4, 8, 1)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isCapsuleGeometry")
public final class CapsuleGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    public struct Parameters: Sendable, Equatable {
        public var radius: Float
        public var height: Float
        public var capSegments: Float
        public var radialSegments: Float
        public var heightSegments: Float

        public init(
            radius: Float = 1,
            height: Float = 1,
            capSegments: Float = 4,
            radialSegments: Float = 8,
            heightSegments: Float = 1
        ) {
            self.radius = radius
            self.height = height
            self.capSegments = capSegments
            self.radialSegments = radialSegments
            self.heightSegments = heightSegments
        }
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: Float = 1,
        _ height: Float = 1,
        _ capSegments: Float = 4,
        _ radialSegments: Float = 8,
        _ heightSegments: Float = 1
    ) {
        parameters = Parameters(
            radius: radius,
            height: height,
            capSegments: capSegments,
            radialSegments: radialSegments,
            heightSegments: heightSegments
        )
        super.init()
        type = "CapsuleGeometry"

        let height = Swift.max(0, height)
        let capCount = Swift.max(1, Int(floor(capSegments)))
        let radialCount = Swift.max(3, Int(floor(radialSegments)))
        let heightCount = Swift.max(1, Int(floor(heightSegments)))

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        let halfHeight = height / 2
        let capArcLength = (.pi / 2) * radius
        let cylinderPartLength = height
        let totalArcLength = 2 * capArcLength + cylinderPartLength

        let numVerticalSegments = capCount * 2 + heightCount
        let verticesPerRow = radialCount + 1

        var normal = Vector3()
        var vertex = Vector3()

        for iy in 0...numVerticalSegments {
            var currentArcLength: Float = 0
            var profileY: Float = 0
            var profileRadius: Float = 0
            var normalYComponent: Float = 0

            if iy <= capCount {
                let segmentProgress = Float(iy) / Float(capCount)
                let angle = (segmentProgress * .pi) / 2
                profileY = -halfHeight - radius * cos(angle)
                profileRadius = radius * sin(angle)
                normalYComponent = -radius * cos(angle)
                currentArcLength = segmentProgress * capArcLength
            } else if iy <= capCount + heightCount {
                let segmentProgress = Float(iy - capCount) / Float(heightCount)
                profileY = -halfHeight + segmentProgress * height
                profileRadius = radius
                normalYComponent = 0
                currentArcLength = capArcLength + segmentProgress * cylinderPartLength
            } else {
                let segmentProgress = Float(iy - capCount - heightCount) / Float(capCount)
                let angle = (segmentProgress * .pi) / 2
                profileY = halfHeight + radius * sin(angle)
                profileRadius = radius * cos(angle)
                normalYComponent = radius * sin(angle)
                currentArcLength = capArcLength + cylinderPartLength + segmentProgress * capArcLength
            }

            let v = Swift.max(0, Swift.min(1, currentArcLength / totalArcLength))

            var uOffset: Float = 0
            if iy == 0 {
                uOffset = 0.5 / Float(radialCount)
            } else if iy == numVerticalSegments {
                uOffset = -0.5 / Float(radialCount)
            }

            for ix in 0...radialCount {
                let u = Float(ix) / Float(radialCount)
                let theta = u * .pi * 2

                let sinTheta = sin(theta)
                let cosTheta = cos(theta)

                vertex.x = -profileRadius * cosTheta
                vertex.y = profileY
                vertex.z = profileRadius * sinTheta
                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normal.set(-profileRadius * cosTheta, normalYComponent, profileRadius * sinTheta)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(u + uOffset)
                uvs.append(v)
            }

            if iy > 0 {
                let prevIndexRow = (iy - 1) * verticesPerRow
                for ix in 0..<radialCount {
                    let i1 = prevIndexRow + ix
                    let i2 = prevIndexRow + ix + 1
                    let i3 = iy * verticesPerRow + ix
                    let i4 = iy * verticesPerRow + ix + 1

                    indices.append(i1)
                    indices.append(i2)
                    indices.append(i3)
                    indices.append(i2)
                    indices.append(i4)
                    indices.append(i3)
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
        if let source = source as? CapsuleGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> CapsuleGeometry {
        let cloned = CapsuleGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "height": parameters.height,
            "capSegments": parameters.capSegments,
            "radialSegments": parameters.radialSegments,
            "heightSegments": parameters.heightSegments,
        ]
    }
}
