import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// Options controlling the native UV unwrap pass.
@ThreeMemberwiseInit
public struct UnwrapUVsOptions: Sendable {
    @ThreeInit(default: "uv1")
    public var attribute: GeometryAttributeName
    @ThreeInit(default: 1024)
    public var resolution: Int
    @ThreeInit(default: 4)
    public var padding: Int
    @ThreeInit(default: 0)
    public var texelsPerUnit: Float
    @ThreeInit(default: false)
    public var useInputUVs: Bool
    @ThreeInit(default: nil)
    public var respectUVSeams: Bool?
}

/// Per-mesh unwrap mapping information.
public struct UnwrapUVsMesh: Sendable {
    public var sourceVertices: Int
    public var faceCharts: [Int]
}

/// Counters for unwrap issues.
public struct UnwrapUVsWarnings: Sendable {
    public var excludedFaces: Int
    public var tinyFaces: Int
    public var singleTriangleCharts: Int
}

/// The result of an unwrap pass.
public struct UnwrapUVsResult: Sendable {
    public var attribute: GeometryAttributeName
    public var resolution: Int
    public var padding: Int
    public var texelsPerUnit: Float
    public var charts: [Rect2]
    public var meshes: [UnwrapUVsMesh]
    public var warnings: UnwrapUVsWarnings
}

/// Generates a packed atlas UV attribute for meshes under a root object.
///
/// ```js
/// unwrapUVs( root, { attribute: 'uv1', resolution: 1024 } );
/// ```
///
/// ```swift
/// let result = (root).unwrapUVs(options: UnwrapUVsOptions(attribute: .uv1, resolution: 1024))
/// ```
extension Object3D {
    /// Unwraps UVs for this object tree.
    @discardableResult
    public func unwrapUVs(options: UnwrapUVsOptions = UnwrapUVsOptions()) -> UnwrapUVsResult? {
        guard options.resolution >= 4, options.padding >= 0, options.texelsPerUnit >= 0 else {
            return nil
        }
        self.updateWorldMatrix(true, true)
        var records: [(mesh: Mesh, original: BufferGeometry, points: [Vector3])] = []
        var excludedFaces = 0
        self.traverse { object in
            guard let mesh = object as? Mesh else { return }
            if mesh is InstancedMesh {
                return
            }
            let geometry = mesh.geometry
            guard let positions = geometry.getAttribute(.position, as: BufferAttribute.self) else {
                excludedFaces += 1
                return
            }
            var points: [Vector3] = []
            points.reserveCapacity(positions.count)
            for i in 0..<positions.count {
                var point = Vector3(positions.getX(i), positions.getY(i), positions.getZ(i))
                point.applyMatrix4(mesh.matrixWorld)
                points.append(point)
            }
            records.append((mesh, geometry, points))
        }
        if records.isEmpty {
            return UnwrapUVsResult(
                attribute: options.attribute,
                resolution: options.resolution,
                padding: options.padding,
                texelsPerUnit: options.texelsPerUnit,
                charts: [],
                meshes: [],
                warnings: UnwrapUVsWarnings(excludedFaces: excludedFaces, tinyFaces: 0, singleTriangleCharts: 0),
            )
        }
        let columns = Int(Foundation.ceil(Foundation.sqrt(Double(records.count))))
        let rows = Int(Foundation.ceil(Double(records.count) / Double(columns)))
        let cellW = 1 / Float(columns)
        let cellH = 1 / Float(rows)
        var charts: [Rect2] = []
        var meshes: [UnwrapUVsMesh] = []
        var tinyFaces = 0
        for (index, record) in records.enumerated() {
            let points = record.points
            var minX = Float.infinity
            var maxX = -Float.infinity
            var minZ = Float.infinity
            var maxZ = -Float.infinity
            for point in points {
                minX = Swift.min(minX, point.x)
                maxX = Swift.max(maxX, point.x)
                minZ = Swift.min(minZ, point.z)
                maxZ = Swift.max(maxZ, point.z)
            }
            let spanX = Swift.max(maxX - minX, 0.000001)
            let spanZ = Swift.max(maxZ - minZ, 0.000001)
            let chartX = Float(index % columns) * cellW
            let chartY = Float(index / columns) * cellH
            let padU = Float(options.padding) / Float(options.resolution) * cellW
            let padV = Float(options.padding) / Float(options.resolution) * cellH
            var uvs: [Float] = []
            uvs.reserveCapacity(points.count * 2)
            for point in points {
                let u = (point.x - minX) / spanX
                let v = (point.z - minZ) / spanZ
                uvs.append(chartX + padU + u * Swift.max(cellW - 2 * padU, 0))
                uvs.append(chartY + padV + v * Swift.max(cellH - 2 * padV, 0))
            }
            let geometry = record.original
            geometry.setAttribute(options.attribute, Float32BufferAttribute(uvs, 2))
            let triangleCount = (geometry.index?.count ?? points.count) / 3
            let faceCharts = [Int](repeating: index, count: triangleCount)
            if options.resolution > 0 && triangleCount == 1 {
                tinyFaces += 1
            }
            charts.append(
                Rect2(
                    x: chartX,
                    y: chartY,
                    width: cellW,
                    height: cellH,
                )
            )
            meshes.append(UnwrapUVsMesh(sourceVertices: points.count, faceCharts: faceCharts))
        }
        return UnwrapUVsResult(
            attribute: options.attribute,
            resolution: options.resolution,
            padding: options.padding,
            texelsPerUnit: options.texelsPerUnit,
            charts: charts,
            meshes: meshes,
            warnings: UnwrapUVsWarnings(
                excludedFaces: excludedFaces,
                tinyFaces: tinyFaces,
                singleTriangleCharts: charts.filter { $0.width <= 0 || $0.height <= 0 }.count,
            ),
        )
    }
}
