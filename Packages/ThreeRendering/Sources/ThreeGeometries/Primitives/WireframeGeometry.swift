import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A helper geometry that visualizes a source geometry as a wireframe.
///
/// ```js
/// const geometry = new THREE.SphereGeometry();
/// const wireframe = new THREE.WireframeGeometry( geometry );
/// const line = new THREE.LineSegments( wireframe );
/// scene.add( line );
/// ```
///
/// ```swift
/// let geometry = SphereGeometry()
/// let wireframe = WireframeGeometry(geometry)
/// wireframe.getAttribute(.position)?.count
/// ```
///
/// Serialization of this geometry is not supported.
@ThreeFlag("isWireframeGeometry")
public final class WireframeGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// The source geometry.
        @ThreeInit(default: nil)
        public var geometry: BufferGeometry?
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(_ geometry: BufferGeometry? = nil) {
        parameters = Parameters(geometry: geometry)
        super.init()
        type = .wireframeGeometry

        guard let geometry, let positionAttr = geometry.getAttribute(.position),
            let positionReadable = GeometryTypesSupport.readableAttribute(positionAttr)
        else { return }

        var vertices: [Float] = []
        var edges = Set<String>()
        var start = Vector3()
        var end = Vector3()

        func isUniqueEdge(_ start: Vector3, _ end: Vector3) -> Bool {
            let hash1 = "\((start).wireframeKey())-\((end).wireframeKey())"
            let hash2 = "\((end).wireframeKey())-\((start).wireframeKey())"

            if edges.contains(hash1) || edges.contains(hash2) {
                return false
            }
            edges.insert(hash1)
            edges.insert(hash2)
            return true
        }

        if let indices = geometry.index {
            var groups = geometry.groups
            if groups.isEmpty {
                groups = [GeometryGroup(start: 0, count: indices.count, materialIndex: 0)]
            }

            for group in groups {
                let groupStart = group.start
                let groupCount = group.count
                var i = groupStart
                let limit = groupStart + groupCount
                while i < limit {
                    for j in 0..<3 {
                        let index1 = Int(indices.getX(i + j))
                        let index2 = Int(indices.getX(i + (j + 1) % 3))

                        start.fromBufferAttribute(positionReadable, index1)
                        end.fromBufferAttribute(positionReadable, index2)

                        if isUniqueEdge(start, end) {
                            vertices.append(start.x)
                            vertices.append(start.y)
                            vertices.append(start.z)
                            vertices.append(end.x)
                            vertices.append(end.y)
                            vertices.append(end.z)
                        }
                    }
                    i += 3
                }
            }
        } else {
            let count = positionAttr.count / 3
            for i in 0..<count {
                for j in 0..<3 {
                    let index1 = 3 * i + j
                    let index2 = 3 * i + ((j + 1) % 3)

                    start.fromBufferAttribute(positionReadable, index1)
                    end.fromBufferAttribute(positionReadable, index2)

                    if isUniqueEdge(start, end) {
                        vertices.append(start.x)
                        vertices.append(start.y)
                        vertices.append(start.z)
                        vertices.append(end.x)
                        vertices.append(end.y)
                        vertices.append(end.z)
                    }
                }
            }
        }

        setAttribute(.position, Float32BufferAttribute(vertices, 3))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? WireframeGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> WireframeGeometry {
        let cloned = WireframeGeometry()
        return cloned.copy(self)
    }
}

extension Vector3 {
    fileprivate func wireframeKey() -> String {
        let x = self.x == 0 ? Float(0) : self.x
        let y = self.y == 0 ? Float(0) : self.y
        let z = self.z == 0 ? Float(0) : self.z
        return "\(x),\(y),\(z)"
    }
}
