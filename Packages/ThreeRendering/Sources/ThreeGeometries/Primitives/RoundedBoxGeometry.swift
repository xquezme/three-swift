import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A box geometry with rounded corners and edges.
///
/// ```js
/// const geometry = new RoundedBoxGeometry();
/// const material = new THREE.MeshStandardMaterial( { color: 0x00ff00 } );
/// const cube = new THREE.Mesh( geometry, material );
/// scene.add( cube );
/// ```
///
/// ```swift
/// let geometry = RoundedBoxGeometry()
/// let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00))
/// let cube = Mesh(geometry, material)
/// scene.add(cube)
/// ```
@ThreeFlag("isRoundedBoxGeometry")
public final class RoundedBoxGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var width: Float
        @ThreeInit(default: 1)
        public var height: Float
        @ThreeInit(default: 1)
        public var depth: Float
        @ThreeInit(default: 2)
        public var segments: Int
        @ThreeInit(default: 0.1)
        public var radius: Float
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    /// Creates a rounded box geometry.
    public init(
        _ width: Float = 1,
        _ height: Float = 1,
        _ depth: Float = 1,
        segments: Int = 2,
        radius: Float = 0.1,
    ) {
        let totalSegments = segments * 2 + 1
        let clampedRadius = Swift.min(width / 2, height / 2, depth / 2, radius)
        parameters = Parameters(
            width: width,
            height: height,
            depth: depth,
            segments: segments,
            radius: clampedRadius,
        )
        super.init()
        type = .roundedBoxGeometry

        let base = BoxGeometry(
            1,
            1,
            1,
            Float(totalSegments),
            Float(totalSegments),
            Float(totalSegments),
        )
        if totalSegments == 1 {
            copyGeometryData(from: base)
            return
        }
        let nonIndexed = base.toNonIndexed()
        copyGeometryData(from: nonIndexed)
        index = nil

        guard let positionAttribute = getAttribute(.position, as: BufferAttribute.self),
            let normalAttribute = getAttribute(.normal, as: BufferAttribute.self),
            let uvAttribute = getAttribute(.uv, as: BufferAttribute.self)
        else { return }

        var box = Vector3(width, height, depth)
        box.divideScalar(2)
        box.subScalar(clampedRadius)
        let vertexCount = positionAttribute.count
        let faceTris = Float(positionAttribute.array.length) / 6
        let halfSegmentSize = 0.5 / Float(totalSegments)
        var faceDirVector = Vector3()

        for vertex in 0..<vertexCount {
            let position = Vector3(
                positionAttribute.getX(vertex),
                positionAttribute.getY(vertex),
                positionAttribute.getZ(vertex),
            )
            var normal = position.clone()
            normal.x -= roundedSign(normal.x) * halfSegmentSize
            normal.y -= roundedSign(normal.y) * halfSegmentSize
            normal.z -= roundedSign(normal.z) * halfSegmentSize
            normal.normalize()

            let localIndex = vertex * 3
            positionAttribute.setX(vertex, box.x * roundedSign(position.x) + normal.x * clampedRadius)
            positionAttribute.setY(vertex, box.y * roundedSign(position.y) + normal.y * clampedRadius)
            positionAttribute.setZ(vertex, box.z * roundedSign(position.z) + normal.z * clampedRadius)
            normalAttribute.setX(vertex, normal.x)
            normalAttribute.setY(vertex, normal.y)
            normalAttribute.setZ(vertex, normal.z)

            let side = Swift.min(5, Int(Float(localIndex) / faceTris))
            let u: Float
            let v: Float
            switch side {
            case 0:
                faceDirVector.set(1, 0, 0)
                u = getUv(faceDirVector, normal, "z", "y", clampedRadius, depth)
                v = 1.0 - getUv(faceDirVector, normal, "y", "z", clampedRadius, height)
            case 1:
                faceDirVector.set(-1, 0, 0)
                u = 1.0 - getUv(faceDirVector, normal, "z", "y", clampedRadius, depth)
                v = 1.0 - getUv(faceDirVector, normal, "y", "z", clampedRadius, height)
            case 2:
                faceDirVector.set(0, 1, 0)
                u = 1.0 - getUv(faceDirVector, normal, "x", "z", clampedRadius, width)
                v = getUv(faceDirVector, normal, "z", "x", clampedRadius, depth)
            case 3:
                faceDirVector.set(0, -1, 0)
                u = 1.0 - getUv(faceDirVector, normal, "x", "z", clampedRadius, width)
                v = 1.0 - getUv(faceDirVector, normal, "z", "x", clampedRadius, depth)
            case 4:
                faceDirVector.set(0, 0, 1)
                u = 1.0 - getUv(faceDirVector, normal, "x", "y", clampedRadius, width)
                v = 1.0 - getUv(faceDirVector, normal, "y", "x", clampedRadius, height)
            default:
                faceDirVector.set(0, 0, -1)
                u = getUv(faceDirVector, normal, "x", "y", clampedRadius, width)
                v = 1.0 - getUv(faceDirVector, normal, "y", "x", clampedRadius, height)
            }
            uvAttribute.setX(vertex, u)
            uvAttribute.setY(vertex, v)
        }
    }

    /// Creates a rounded box geometry from a JSON object.
    public static func fromJSON(_ data: [String: Any]) -> RoundedBoxGeometry {
        RoundedBoxGeometry(
            (data["width"] as? NSNumber)?.floatValue ?? 1,
            (data["height"] as? NSNumber)?.floatValue ?? 1,
            (data["depth"] as? NSNumber)?.floatValue ?? 1,
            segments: (data["segments"] as? NSNumber)?.intValue ?? 2,
            radius: (data["radius"] as? NSNumber)?.floatValue ?? 0.1,
        )
    }

    private func copyGeometryData(from source: BufferGeometry) {
        for (name, attribute) in source.attributes {
            setAttribute(name, attribute.clone())
        }
        morphAttributes = source.morphAttributes
        groups = source.groups
    }

    private func roundedSign(_ value: Float) -> Float {
        if value > 0 { return 1 }
        if value < 0 { return -1 }
        return 0
    }

    private func component(_ vector: Vector3, _ axis: String) -> Float {
        switch axis {
        case "x": return vector.x
        case "y": return vector.y
        default: return vector.z
        }
    }

    private func setComponent(_ vector: inout Vector3, _ axis: String, _ value: Float) {
        switch axis {
        case "x": vector.x = value
        case "y": vector.y = value
        default: vector.z = value
        }
    }

    private func getUv(
        _ faceDirVector: Vector3,
        _ normal: Vector3,
        _ uvAxis: String,
        _ projectionAxis: String,
        _ radius: Float,
        _ sideLength: Float,
    ) -> Float {
        let totalArcLength = 2 * Float.pi * radius / 4
        let centerLength = Swift.max(sideLength - 2 * radius, 0)
        let halfArc = Float.pi / 4
        var tempNormal = normal
        setComponent(&tempNormal, projectionAxis, 0)
        tempNormal.normalize()
        let arcUvRatio = 0.5 * totalArcLength / (totalArcLength + centerLength)
        let arcAngleRatio = 1.0 - (tempNormal.angleTo(faceDirVector) / halfArc)
        if roundedSign(component(tempNormal, uvAxis)) == 1 {
            return arcAngleRatio * arcUvRatio
        }
        let lenUv = centerLength / (totalArcLength + centerLength)
        return lenUv + arcUvRatio + arcUvRatio * (1.0 - arcAngleRatio)
    }
}
