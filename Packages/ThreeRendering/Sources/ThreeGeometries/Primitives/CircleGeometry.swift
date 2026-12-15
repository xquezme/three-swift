import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A circle geometry built from triangular segments around a central point.
///
/// ```js
/// const geometry = new THREE.CircleGeometry( 5, 32 );
/// const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
/// const circle = new THREE.Mesh( geometry, material );
/// scene.add( circle );
/// ```
///
/// ```swift
/// let geometry = CircleGeometry(5, 32)
/// geometry.computeBoundingBox()
/// ```
@ThreeFlag("isCircleGeometry")
public final class CircleGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: 1)
        public var radius: Float
        @ThreeInit(default: 32)
        public var segments: Float
        @ThreeInit(default: 0)
        public var thetaStart: Float
        @ThreeInit(default: Float.pi * 2)
        public var thetaLength: Float
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ radius: Float = 1,
        _ segments: Float = 32,
        _ thetaStart: Float = 0,
        _ thetaLength: Float = .pi * 2,
    ) {
        parameters = Parameters(radius: radius, segments: segments, thetaStart: thetaStart, thetaLength: thetaLength)
        super.init()
        type = .circleGeometry

        let segmentCount = Swift.max(3, Int(Foundation.floor(segments)))

        var indices: [Int] = []
        var vertices: [Float] = []
        var normals: [Float] = []
        var uvs: [Float] = []

        var vertex = Vector3()

        vertices.append(0)
        vertices.append(0)
        vertices.append(0)
        normals.append(0)
        normals.append(0)
        normals.append(1)
        uvs.append(0.5)
        uvs.append(0.5)

        for s in 0...segmentCount {
            let segment = thetaStart + Float(s) / Float(segmentCount) * thetaLength
            vertex.x = radius * Foundation.cos(segment)
            vertex.y = radius * Foundation.sin(segment)
            vertex.z = 0

            vertices.append(vertex.x)
            vertices.append(vertex.y)
            vertices.append(vertex.z)

            normals.append(0)
            normals.append(0)
            normals.append(1)

            let uvX = (vertex.x / radius + 1) / 2
            let uvY = (vertex.y / radius + 1) / 2
            uvs.append(uvX)
            uvs.append(uvY)
        }

        for i in 1...segmentCount {
            indices.append(i)
            indices.append(i + 1)
            indices.append(0)
        }

        setIndex(indices)
        setAttribute(.position, Float32BufferAttribute(vertices, 3))
        setAttribute(.normal, Float32BufferAttribute(normals, 3))
        setAttribute(.uv, Float32BufferAttribute(uvs, 2))
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? CircleGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> CircleGeometry {
        let cloned = CircleGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "radius": parameters.radius,
            "segments": parameters.segments,
            "thetaStart": parameters.thetaStart,
            "thetaLength": parameters.thetaLength,
        ]
    }
}
