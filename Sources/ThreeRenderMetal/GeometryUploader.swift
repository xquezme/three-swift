import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMath

@MainActor
struct GeometryGPUData {
    let vertexBuffer: MetalBufferHandle
    let indexBuffer: MetalBufferHandle?
    let indexFormat: MTLIndexType?
    let vertexCount: Int
    let indexCount: Int?
}

/// Identifies the geometry attribute state that a cached GPU buffer was built from.
struct GeometrySignature: Equatable {
    struct Attribute: Equatable {
        let object: ObjectIdentifier
        let version: Int
        let count: Int
        let itemSize: Int
        let kind: MathUtils.TypedArrayKind
    }

    let position: Attribute
    let uv: Attribute?
    let uv1: Attribute?
    let uv2: Attribute?
    let normal: Attribute?
    let color: Attribute?
    let index: Attribute?
    let indexKind: MathUtils.TypedArrayKind?

    @MainActor
    init?(geometry: BufferGeometry) {
        guard let position = geometry.attributes["position"] else { return nil }
        self.position = Self.signature(of: position)
        uv = geometry.attributes["uv"].map(Self.signature)
        uv1 = geometry.attributes["uv1"].map(Self.signature)
        uv2 = geometry.attributes["uv2"].map(Self.signature)
        normal = geometry.attributes["normal"].map(Self.signature)
        color = geometry.attributes["color"].map(Self.signature)
        index = geometry.index.map(Self.signature)
        indexKind = geometry.index?.array.kind
    }

    @MainActor
    private static func signature(of attribute: any GeometryAttribute) -> Attribute {
        Attribute(
            object: ObjectIdentifier(attribute),
            version: attributeVersion(attribute),
            count: attribute.count,
            itemSize: attribute.itemSize,
            kind: attribute.array.kind
        )
    }

    @MainActor
    private static func attributeVersion(_ attribute: any GeometryAttribute) -> Int {
        if let buffer = attribute as? BufferAttribute { return buffer.version }
        if let interleaved = attribute as? InterleavedBufferAttribute { return interleaved.data.version }
        return 0
    }
}

/// Uploads and caches interleaved position/uv/normal/color/uv1/uv2 vertex buffers and index buffers.
///
/// Geometries without a `normal` attribute receive area-weighted smooth vertex normals computed
/// from their triangles at upload time; degenerate normals fall back to `(0, 0, 1)`.
@MainActor
final class GeometryUploader {
    /// Bytes per vertex: position float3, uv float2, normal float3, color float4, uv1 float2, uv2 float2.
    static let vertexStride = 64
    static let vertexFloatCount = 16

    private let bufferUploader: BufferUploader
    private var cache: [Int: Entry] = [:]

    private struct Entry {
        let signature: GeometrySignature
        let data: GeometryGPUData
    }

    init(bufferUploader: BufferUploader) {
        self.bufferUploader = bufferUploader
    }

    var cachedCount: Int { cache.count }

    func upload(_ geometry: BufferGeometry) throws -> GeometryGPUData? {
        guard let position = geometry.attributes["position"],
              position.itemSize >= 3,
              position.count > 0,
              let signature = GeometrySignature(geometry: geometry)
        else {
            return nil
        }
        if let entry = cache[geometry.id], entry.signature == signature {
            return entry.data
        }

        let uv = geometry.attributes["uv"]
        let uv1 = geometry.attributes["uv1"]
        let uv2 = geometry.attributes["uv2"]
        let color = geometry.attributes["color"]
        let normalAttribute = geometry.attributes["normal"]
        let vertexCount = position.count
        let fallbackNormals: [Float]?
        if let normalAttribute, normalAttribute.count == vertexCount, normalAttribute.itemSize >= 3 {
            fallbackNormals = nil
        } else {
            fallbackNormals = Self.computedNormals(geometry: geometry, position: position)
        }
        var vertices = [Float](repeating: 0, count: vertexCount * Self.vertexFloatCount)
        for index in 0..<vertexCount {
            let base = index * Self.vertexFloatCount
            vertices[base] = position.getX(index)
            vertices[base + 1] = position.getY(index)
            vertices[base + 2] = position.getZ(index)
            if let uv {
                vertices[base + 3] = uv.getX(index)
                vertices[base + 4] = uv.getY(index)
            }
            if let normalAttribute, fallbackNormals == nil {
                vertices[base + 5] = normalAttribute.getX(index)
                vertices[base + 6] = normalAttribute.getY(index)
                vertices[base + 7] = normalAttribute.getZ(index)
            } else if let fallbackNormals {
                vertices[base + 5] = fallbackNormals[index * 3]
                vertices[base + 6] = fallbackNormals[index * 3 + 1]
                vertices[base + 7] = fallbackNormals[index * 3 + 2]
            } else {
                vertices[base + 7] = 1
            }
            if let color {
                vertices[base + 8] = color.getX(index)
                vertices[base + 9] = color.getY(index)
                vertices[base + 10] = color.getZ(index)
                vertices[base + 11] = color.itemSize >= 4 ? color.getW(index) : 1
            } else {
                vertices[base + 8] = 1
                vertices[base + 9] = 1
                vertices[base + 10] = 1
                vertices[base + 11] = 1
            }
            if let uv1 {
                vertices[base + 12] = uv1.getX(index)
                vertices[base + 13] = uv1.getY(index)
            }
            if let uv2 {
                vertices[base + 14] = uv2.getX(index)
                vertices[base + 15] = uv2.getY(index)
            }
        }
        let vertexBuffer = try bufferUploader.upload(vertices)

        var indexBuffer: MetalBufferHandle?
        var indexFormat: MTLIndexType?
        var indexCount: Int?
        if let index = geometry.index {
            guard index.count > 0 else { return nil }
            let needsUInt32 = index.array.kind == .uint32 || maximumIndex(in: index) > 65_535
            if needsUInt32 {
                var values = [UInt32]()
                values.reserveCapacity(index.count)
                for component in 0..<index.count {
                    values.append(UInt32(max(0, Int(index.array[component]))))
                }
                indexBuffer = try bufferUploader.upload(values)
                indexFormat = .uint32
            } else {
                var values = [UInt16]()
                values.reserveCapacity(index.count)
                for component in 0..<index.count {
                    values.append(UInt16(clamping: Int(index.array[component])))
                }
                indexBuffer = try bufferUploader.upload(values)
                indexFormat = .uint16
            }
            indexCount = index.count
        }

        let data = GeometryGPUData(
            vertexBuffer: vertexBuffer,
            indexBuffer: indexBuffer,
            indexFormat: indexFormat,
            vertexCount: vertexCount,
            indexCount: indexCount
        )
        cache[geometry.id] = Entry(signature: signature, data: data)
        return data
    }

    func invalidateAll() {
        cache.removeAll()
    }

    private static func computedNormals(
        geometry: BufferGeometry,
        position: any GeometryAttribute
    ) -> [Float] {
        let vertexCount = position.count
        var normals = [Float](repeating: 0, count: vertexCount * 3)

        func accumulate(_ a: Int, _ b: Int, _ c: Int) {
            guard a >= 0, b >= 0, c >= 0, a < vertexCount, b < vertexCount, c < vertexCount else {
                return
            }
            let ax = position.getX(a), ay = position.getY(a), az = position.getZ(a)
            let bx = position.getX(b), by = position.getY(b), bz = position.getZ(b)
            let cx = position.getX(c), cy = position.getY(c), cz = position.getZ(c)
            let abx = bx - ax, aby = by - ay, abz = bz - az
            let acx = cx - ax, acy = cy - ay, acz = cz - az
            let nx = aby * acz - abz * acy
            let ny = abz * acx - abx * acz
            let nz = abx * acy - aby * acx
            for vertex in [a, b, c] {
                normals[vertex * 3] += nx
                normals[vertex * 3 + 1] += ny
                normals[vertex * 3 + 2] += nz
            }
        }

        if let index = geometry.index {
            var i = 0
            while i + 2 < index.count {
                accumulate(Int(index.getX(i)), Int(index.getX(i + 1)), Int(index.getX(i + 2)))
                i += 3
            }
        } else {
            var i = 0
            while i + 2 < vertexCount {
                accumulate(i, i + 1, i + 2)
                i += 3
            }
        }

        for vertex in 0..<vertexCount {
            let x = normals[vertex * 3]
            let y = normals[vertex * 3 + 1]
            let z = normals[vertex * 3 + 2]
            let length = (x * x + y * y + z * z).squareRoot()
            if length > 0, length.isFinite {
                normals[vertex * 3] = x / length
                normals[vertex * 3 + 1] = y / length
                normals[vertex * 3 + 2] = z / length
            } else {
                normals[vertex * 3] = 0
                normals[vertex * 3 + 1] = 0
                normals[vertex * 3 + 2] = 1
            }
        }
        return normals
    }

    private func maximumIndex(in index: BufferAttribute) -> Int {
        var maximum = 0
        for component in 0..<index.count {
            maximum = max(maximum, Int(index.array[component]))
        }
        return maximum
    }
}
