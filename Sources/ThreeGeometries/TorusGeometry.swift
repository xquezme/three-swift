import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a torus.
///
/// ```js
/// const geometry = new THREE.TorusGeometry( 10, 3, 16, 100 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const torus = new THREE.Mesh( geometry, material );
/// scene.add( torus );
/// ```
///
/// ```swift
/// let geometry = TorusGeometry(10, 3, 16, 100)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isTorusGeometry")
public final class TorusGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    public struct Parameters: Sendable, Equatable {
        public var radius: Float
        public var tube: Float
        public var radialSegments: Float
        public var tubularSegments: Float
        public var arc: Float
        public var thetaStart: Float
        public var thetaLength: Float

        public init(
            radius: Float = 1,
            tube: Float = 0.4,
            radialSegments: Float = 12,
            tubularSegments: Float = 48,
            arc: Float = .pi * 2,
            thetaStart: Float = 0,
            thetaLength: Float = .pi * 2
        ) {
            self.radius = radius
            self.tube = tube
            self.radialSegments = radialSegments
            self.tubularSegments = tubularSegments
            self.arc = arc
            self.thetaStart = thetaStart
            self.thetaLength = thetaLength
        }
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: Float = 1,
        _ tube: Float = 0.4,
        _ radialSegments: Float = 12,
        _ tubularSegments: Float = 48,
        _ arc: Float = .pi * 2,
        _ thetaStart: Float = 0,
        _ thetaLength: Float = .pi * 2
    ) {
        parameters = Parameters(
            radius: radius,
            tube: tube,
            radialSegments: radialSegments,
            tubularSegments: tubularSegments,
            arc: arc,
            thetaStart: thetaStart,
            thetaLength: thetaLength
        )
        super.init()
        type = "TorusGeometry"

        let radialCount = Int(floor(radialSegments))
        let tubularCount = Int(floor(tubularSegments))

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        var center = Vector3()
        var vertex = Vector3()
        var normal = Vector3()

        for j in 0...radialCount {
            let v = thetaStart + (Float(j) / Float(radialCount)) * thetaLength

            for i in 0...tubularCount {
                let u = Float(i) / Float(tubularCount) * arc

                vertex.x = (radius + tube * cos(v)) * cos(u)
                vertex.y = (radius + tube * cos(v)) * sin(u)
                vertex.z = tube * sin(v)

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                center.x = radius * cos(u)
                center.y = radius * sin(u)
                normal.subVectors(vertex, center)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(Float(i) / Float(tubularCount))
                uvs.append(Float(j) / Float(radialCount))
            }
        }

        for j in 1...Swift.max(1, radialCount) where j <= radialCount {
            for i in 1...Swift.max(1, tubularCount) where i <= tubularCount {
                let a = (tubularCount + 1) * j + i - 1
                let b = (tubularCount + 1) * (j - 1) + i - 1
                let c = (tubularCount + 1) * (j - 1) + i
                let d = (tubularCount + 1) * j + i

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
        if let source = source as? TorusGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> TorusGeometry {
        let cloned = TorusGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "tube": parameters.tube,
            "radialSegments": parameters.radialSegments,
            "tubularSegments": parameters.tubularSegments,
            "arc": parameters.arc,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
