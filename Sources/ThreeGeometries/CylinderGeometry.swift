import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry for a cylinder.
///
/// ```js
/// const geometry = new THREE.CylinderGeometry( 5, 5, 20, 32 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const cylinder = new THREE.Mesh( geometry, material );
/// scene.add( cylinder );
/// ```
///
/// ```swift
/// let geometry = CylinderGeometry(5, 5, 20, 32)
/// geometry.computeBoundingBox()
/// ```
@MainActor
@ThreeFlag("isCylinderGeometry")
open class CylinderGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    public struct Parameters: Sendable, Equatable {
        public var radiusTop: Float
        public var radiusBottom: Float
        public var height: Float
        public var radialSegments: Float
        public var heightSegments: Float
        public var openEnded: Bool
        public var thetaStart: Float
        public var thetaLength: Float

        /// The top radius, or the base radius for a cone.
        public var radius: Float {
            radiusTop == 0 ? radiusBottom : radiusTop
        }

        public init(
            radiusTop: Float = 1,
            radiusBottom: Float = 1,
            height: Float = 1,
            radialSegments: Float = 32,
            heightSegments: Float = 1,
            openEnded: Bool = false,
            thetaStart: Float = 0,
            thetaLength: Float = .pi * 2
        ) {
            self.radiusTop = radiusTop
            self.radiusBottom = radiusBottom
            self.height = height
            self.radialSegments = radialSegments
            self.heightSegments = heightSegments
            self.openEnded = openEnded
            self.thetaStart = thetaStart
            self.thetaLength = thetaLength
        }
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radiusTop: Float = 1,
        _ radiusBottom: Float = 1,
        _ height: Float = 1,
        _ radialSegments: Float = 32,
        _ heightSegments: Float = 1,
        _ openEnded: Bool = false,
        _ thetaStart: Float = 0,
        _ thetaLength: Float = .pi * 2
    ) {
        parameters = Parameters(
            radiusTop: radiusTop,
            radiusBottom: radiusBottom,
            height: height,
            radialSegments: radialSegments,
            heightSegments: heightSegments,
            openEnded: openEnded,
            thetaStart: thetaStart,
            thetaLength: thetaLength
        )
        super.init()
        type = "CylinderGeometry"

        let radialCount = Int(floor(radialSegments))
        let heightCount = Int(floor(heightSegments))

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        var index = 0
        var indexArray: [[Int]] = []
        let halfHeight = height / 2
        var groupStart = 0

        func generateTorso() {
            var normal = Vector3()
            var vertex = Vector3()
            var groupCount = 0

            let slope = (radiusBottom - radiusTop) / height

            for y in 0...heightCount {
                var indexRow: [Int] = []
                let v = Float(y) / Float(heightCount)
                let radius = v * (radiusBottom - radiusTop) + radiusTop

                for x in 0...radialCount {
                    let u = Float(x) / Float(radialCount)
                    let theta = u * thetaLength + thetaStart
                    let sinTheta = sin(theta)
                    let cosTheta = cos(theta)

                    vertex.x = radius * sinTheta
                    vertex.y = -v * height + halfHeight
                    vertex.z = radius * cosTheta
                    vertices.append(vertex.x)
                    vertices.append(vertex.y)
                    vertices.append(vertex.z)

                    normal.set(sinTheta, slope, cosTheta)
                    normal.normalize()
                    normals.append(normal.x)
                    normals.append(normal.y)
                    normals.append(normal.z)

                    uvs.append(u)
                    uvs.append(1 - v)

                    indexRow.append(index)
                    index += 1
                }
                indexArray.append(indexRow)
            }

            for x in 0..<radialCount {
                for y in 0..<heightCount {
                    let a = indexArray[y][x]
                    let b = indexArray[y + 1][x]
                    let c = indexArray[y + 1][x + 1]
                    let d = indexArray[y][x + 1]

                    if radiusTop > 0 || y != 0 {
                        indices.append(a)
                        indices.append(b)
                        indices.append(d)
                        groupCount += 3
                    }

                    if radiusBottom > 0 || y != heightCount - 1 {
                        indices.append(b)
                        indices.append(c)
                        indices.append(d)
                        groupCount += 3
                    }
                }
            }

            self.addGroup(groupStart, groupCount, 0)
            groupStart += groupCount
        }

        func generateCap(_ top: Bool) {
            let centerIndexStart = index

            var uv = Vector2()
            var vertex = Vector3()
            var groupCount = 0

            let radius = top ? radiusTop : radiusBottom
            let sign: Float = top ? 1 : -1

            if radialCount > 0 {
                for _ in 1...radialCount {
                    vertices.append(0)
                    vertices.append(halfHeight * sign)
                    vertices.append(0)

                    normals.append(0)
                    normals.append(sign)
                    normals.append(0)

                    uvs.append(0.5)
                    uvs.append(0.5)

                    index += 1
                }
            }

            let centerIndexEnd = index

            for x in 0...radialCount {
                let u = Float(x) / Float(radialCount)
                let theta = u * thetaLength + thetaStart
                let cosTheta = cos(theta)
                let sinTheta = sin(theta)

                vertex.x = radius * sinTheta
                vertex.y = halfHeight * sign
                vertex.z = radius * cosTheta
                vertices.append(vertex.x)
                vertices.append(vertex.y)
                vertices.append(vertex.z)

                normals.append(0)
                normals.append(sign)
                normals.append(0)

                uv.x = (cosTheta * 0.5) + 0.5
                uv.y = (sinTheta * 0.5 * sign) + 0.5
                uvs.append(uv.x)
                uvs.append(uv.y)

                index += 1
            }

            for x in 0..<radialCount {
                let c = centerIndexStart + x
                let i = centerIndexEnd + x
                if top {
                    indices.append(i)
                    indices.append(i + 1)
                    indices.append(c)
                } else {
                    indices.append(i + 1)
                    indices.append(i)
                    indices.append(c)
                }
                groupCount += 3
            }

            self.addGroup(groupStart, groupCount, top ? 1 : 2)
            groupStart += groupCount
        }

        generateTorso()

        if !openEnded {
            if radiusTop > 0 { generateCap(true) }
            if radiusBottom > 0 { generateCap(false) }
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? CylinderGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> CylinderGeometry {
        let cloned = CylinderGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radiusTop": parameters.radiusTop,
            "radiusBottom": parameters.radiusBottom,
            "height": parameters.height,
            "radialSegments": parameters.radialSegments,
            "heightSegments": parameters.heightSegments,
            "openEnded": parameters.openEnded,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
