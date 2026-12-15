import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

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
@ThreeFlag("isTorusGeometry")
public final class TorusGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var radius: Float
        @ThreeInit(default: 0.4)
        public var tube: Float
        @ThreeInit(default: 12)
        public var radialSegments: Float
        @ThreeInit(default: 48)
        public var tubularSegments: Float
        @ThreeInit(default: Float.pi * 2)
        public var arc: Float
        @ThreeInit(default: 0)
        public var thetaStart: Float
        @ThreeInit(default: Float.pi * 2)
        public var thetaLength: Float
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
        _ thetaLength: Float = .pi * 2,
    ) {
        parameters = Parameters(
            radius: radius,
            tube: tube,
            radialSegments: radialSegments,
            tubularSegments: tubularSegments,
            arc: arc,
            thetaStart: thetaStart,
            thetaLength: thetaLength,
        )
        super.init()
        type = .torusGeometry

        let radialCount = Int(Foundation.floor(radialSegments))
        let tubularCount = Int(Foundation.floor(tubularSegments))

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

                vertex.x = (radius + tube * Foundation.cos(v)) * Foundation.cos(u)
                vertex.y = (radius + tube * Foundation.cos(v)) * Foundation.sin(u)
                vertex.z = tube * Foundation.sin(v)

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                center.x = radius * Foundation.cos(u)
                center.y = radius * Foundation.sin(u)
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
        setAttribute(.position, Float32BufferAttribute(vertices, 3))
        setAttribute(.normal, Float32BufferAttribute(normals, 3))
        setAttribute(.uv, Float32BufferAttribute(uvs, 2))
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
