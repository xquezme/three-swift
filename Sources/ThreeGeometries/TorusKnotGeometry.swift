import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A torus knot whose shape is defined by the coprime integers `p` and `q`.
///
/// ```js
/// const geometry = new THREE.TorusKnotGeometry( 10, 3, 100, 16 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const torusKnot = new THREE.Mesh( geometry, material );
/// scene.add( torusKnot );
/// ```
///
/// ```swift
/// let geometry = TorusKnotGeometry(10, 3, 100, 16)
/// geometry.computeBoundingSphere()
/// ```
@MainActor
@ThreeFlag("isTorusKnotGeometry")
public final class TorusKnotGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    public struct Parameters: Sendable, Equatable {
        public var radius: Float
        public var tube: Float
        public var tubularSegments: Float
        public var radialSegments: Float
        public var p: Float
        public var q: Float

        public init(
            radius: Float = 1,
            tube: Float = 0.4,
            tubularSegments: Float = 64,
            radialSegments: Float = 8,
            p: Float = 2,
            q: Float = 3
        ) {
            self.radius = radius
            self.tube = tube
            self.tubularSegments = tubularSegments
            self.radialSegments = radialSegments
            self.p = p
            self.q = q
        }
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: Float = 1,
        _ tube: Float = 0.4,
        _ tubularSegments: Float = 64,
        _ radialSegments: Float = 8,
        _ p: Float = 2,
        _ q: Float = 3
    ) {
        parameters = Parameters(
            radius: radius,
            tube: tube,
            tubularSegments: tubularSegments,
            radialSegments: radialSegments,
            p: p,
            q: q
        )
        super.init()
        type = "TorusKnotGeometry"

        let tubularCount = Int(floor(tubularSegments))
        let radialCount = Int(floor(radialSegments))

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        var vertex = Vector3()
        var normal = Vector3()

        var P1 = Vector3()
        var P2 = Vector3()

        var B = Vector3()
        var T = Vector3()
        var N = Vector3()

        func calculatePositionOnCurve(_ u: Float, _ p: Float, _ q: Float, _ radius: Float, _ position: inout Vector3) {
            let cu = cos(u)
            let su = sin(u)
            let quOverP = q / p * u
            let cs = cos(quOverP)

            position.x = radius * (2 + cs) * 0.5 * cu
            position.y = radius * (2 + cs) * su * 0.5
            position.z = radius * sin(quOverP) * 0.5
        }

        for i in 0...tubularCount {
            let u = Float(i) / Float(tubularCount) * p * .pi * 2

            calculatePositionOnCurve(u, p, q, radius, &P1)
            calculatePositionOnCurve(u + 0.01, p, q, radius, &P2)

            T.subVectors(P2, P1)
            N.addVectors(P2, P1)
            B.crossVectors(T, N)
            N.crossVectors(B, T)

            B.normalize()
            N.normalize()

            for j in 0...radialCount {
                let v = Float(j) / Float(radialCount) * .pi * 2
                let cx = -tube * cos(v)
                let cy = tube * sin(v)

                vertex.x = P1.x + (cx * N.x + cy * B.x)
                vertex.y = P1.y + (cx * N.y + cy * B.y)
                vertex.z = P1.z + (cx * N.z + cy * B.z)

                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normal.subVectors(vertex, P1)
                normal.normalize()
                normals.append(normal.x)
                normals.append(normal.y)
                normals.append(normal.z)

                uvs.append(Float(i) / Float(tubularCount))
                uvs.append(Float(j) / Float(radialCount))
            }
        }

        if tubularCount > 0, radialCount > 0 {
            for j in 1...tubularCount {
                for i in 1...radialCount {
                    let a = (radialCount + 1) * (j - 1) + (i - 1)
                    let b = (radialCount + 1) * j + (i - 1)
                    let c = (radialCount + 1) * j + i
                    let d = (radialCount + 1) * (j - 1) + i

                    indices.append(a)
                    indices.append(b)
                    indices.append(d)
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
        if let source = source as? TorusKnotGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> TorusKnotGeometry {
        let cloned = TorusKnotGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "tube": parameters.tube,
            "tubularSegments": parameters.tubularSegments,
            "radialSegments": parameters.radialSegments,
            "p": parameters.p,
            "q": parameters.q,
        ]
    }
}
