import CoreGraphics
import Foundation
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
struct GeometryGPUData {
    let vertexBuffer: MetalBufferHandle
    let indexBuffer: MetalBufferHandle?
    let indexFormat: MTLIndexType?
    let vertexCount: Int
    let indexCount: Int?
}

/// Identifies the geometry attribute state that a cached GPU buffer was built from.
struct GeometrySignature: Equatable, Sendable {
    struct Attribute: Equatable, Sendable {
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
    init?(geometry: BufferGeometry) {
        guard let position = geometry.attributes[.position] else { return nil }
        self.position = Self.signature(of: position)
        uv = geometry.attributes[.uv].map(Self.signature)
        uv1 = geometry.attributes[.uv1].map(Self.signature)
        uv2 = geometry.attributes[.uv2].map(Self.signature)
        normal = geometry.attributes[.normal].map(Self.signature)
        color = geometry.attributes[.color].map(Self.signature)
        index = geometry.index.map(Self.signature)
        indexKind = geometry.index?.array.kind
    }
    private static func signature(of attribute: any GeometryAttribute) -> Attribute {
        Attribute(
            object: ObjectIdentifier(attribute),
            version: attributeVersion(attribute),
            count: attribute.count,
            itemSize: attribute.itemSize,
            kind: attribute.array.kind,
        )
    }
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
final class GeometryUploader {
    /// Bytes per vertex: position float3, uv float2, normal float3, color float4, uv1 float2, uv2 float2.
    static let vertexStride = 64
    static let vertexFloatCount = 16

    private let bufferUploader: BufferUploader
    private let uploadBudget: MetalUploadBudget
    private var cache: [Int: Entry] = [:]
    private var cachedBytes = 0
    private var useClock: UInt64 = 0
    private let maximumCacheBytes: Int
    private final class Entry {
        let signature: GeometrySignature
        let data: GeometryGPUData
        weak var owner: BufferGeometry?
        var lastUse: UInt64
        let byteCost: Int

        init(
            signature: GeometrySignature,
            data: GeometryGPUData,
            owner: BufferGeometry,
            lastUse: UInt64,
            byteCost: Int,
        ) {
            self.signature = signature
            self.data = data
            self.owner = owner
            self.lastUse = lastUse
            self.byteCost = byteCost
        }
    }

    init(bufferUploader: BufferUploader, uploadBudget: MetalUploadBudget) {
        self.bufferUploader = bufferUploader
        self.uploadBudget = uploadBudget
        let physical = Int(clamping: ProcessInfo.processInfo.physicalMemory / 8)
        maximumCacheBytes = Swift.max(64 * 1024 * 1024, Swift.min(512 * 1024 * 1024, physical))
    }

    var cachedCount: Int { cache.count }

    func upload(_ geometry: BufferGeometry) throws -> GeometryGPUData? {
        guard let position = geometry.attributes[.position],
            position.itemSize >= 3,
            position.count > 0,
            let signature = GeometrySignature(geometry: geometry)
        else {
            return nil
        }
        if let entry = cache[geometry.id], entry.signature == signature {
            entry.lastUse = nextUseClock()
            return entry.data
        }

        let uv = geometry.attributes[.uv]
        let uv1 = geometry.attributes[.uv1]
        let uv2 = geometry.attributes[.uv2]
        let color = geometry.attributes[.color]
        let normalAttribute = geometry.attributes[.normal]
        let vertexCount = position.count
        let hasNormalAttribute =
            normalAttribute.map { $0.itemSize >= 3 && $0.count >= vertexCount } ?? false
        let estimatedBytes = vertexCount * Self.vertexStride + (geometry.index?.count ?? 0) * 4
        guard uploadBudget.request(estimatedBytes) else { return nil }
        let fallbackNormals: [Float]? =
            hasNormalAttribute
            ? nil
            : Self.computedNormals(geometry: geometry, position: position)
        RenderDiagnostics.recordGeometryUpload()
        let vertexBuffer = try bufferUploader.allocate(
            length: vertexCount * Self.vertexStride
        )
        let vertices = vertexBuffer.contents.bindMemory(
            to: Float.self,
            capacity: vertexCount * Self.vertexFloatCount,
        )
        memset(vertexBuffer.contents, 0, vertexCount * Self.vertexStride)
        let stride = Self.vertexFloatCount
        func copyComponents(_ attribute: any GeometryAttribute, at offset: Int, count components: Int) -> Bool {
            Self.copyComponents(
                attribute,
                components: components,
                into: vertices,
                at: offset,
                stride: stride,
                count: vertexCount,
            )
        }
        if !copyComponents(position, at: 0, count: 3) {
            for index in 0..<vertexCount {
                let base = index * stride
                vertices[base] = Float(position.getX(index))
                vertices[base + 1] = Float(position.getY(index))
                vertices[base + 2] = Float(position.getZ(index))
            }
        }
        if let uv {
            if !copyComponents(uv, at: 3, count: 2) {
                for index in 0..<vertexCount {
                    let base = index * stride
                    vertices[base + 3] = Float(uv.getX(index))
                    vertices[base + 4] = Float(uv.getY(index))
                }
            }
        }
        if let normalAttribute, hasNormalAttribute {
            if !copyComponents(normalAttribute, at: 5, count: 3) {
                for index in 0..<vertexCount {
                    let base = index * stride
                    vertices[base + 5] = Float(normalAttribute.getX(index))
                    vertices[base + 6] = Float(normalAttribute.getY(index))
                    vertices[base + 7] = Float(normalAttribute.getZ(index))
                }
            }
        } else if let fallbackNormals {
            for index in 0..<vertexCount {
                let base = index * stride
                let source = index * 3
                vertices[base + 5] = fallbackNormals[source]
                vertices[base + 6] = fallbackNormals[source + 1]
                vertices[base + 7] = fallbackNormals[source + 2]
            }
        } else {
            for index in 0..<vertexCount {
                vertices[index * stride + 7] = 1
            }
        }
        if let color {
            if color.itemSize >= 4 {
                if !copyComponents(color, at: 8, count: 4) {
                    for index in 0..<vertexCount {
                        let base = index * stride
                        vertices[base + 8] = Float(color.getX(index))
                        vertices[base + 9] = Float(color.getY(index))
                        vertices[base + 10] = Float(color.getZ(index))
                        vertices[base + 11] = Float(color.getW(index))
                    }
                }
            } else {
                if !copyComponents(color, at: 8, count: 3) {
                    for index in 0..<vertexCount {
                        let base = index * stride
                        vertices[base + 8] = Float(color.getX(index))
                        vertices[base + 9] = Float(color.getY(index))
                        vertices[base + 10] = Float(color.getZ(index))
                    }
                }
                for index in 0..<vertexCount {
                    vertices[index * stride + 11] = 1
                }
            }
        } else {
            for index in 0..<vertexCount {
                let base = index * stride + 8
                vertices[base] = 1
                vertices[base + 1] = 1
                vertices[base + 2] = 1
                vertices[base + 3] = 1
            }
        }
        if let uv1 {
            if !copyComponents(uv1, at: 12, count: 2) {
                for index in 0..<vertexCount {
                    let base = index * stride
                    vertices[base + 12] = Float(uv1.getX(index))
                    vertices[base + 13] = Float(uv1.getY(index))
                }
            }
        }
        if let uv2 {
            if !copyComponents(uv2, at: 14, count: 2) {
                for index in 0..<vertexCount {
                    let base = index * stride
                    vertices[base + 14] = Float(uv2.getX(index))
                    vertices[base + 15] = Float(uv2.getY(index))
                }
            }
        }

        var indexBuffer: MetalBufferHandle?
        var indexFormat: MTLIndexType?
        var indexCount: Int?
        if let index = geometry.index {
            guard index.count > 0 else { return nil }
            switch index.array.kind {
            case .uint16:
                let byteCount = index.count * MemoryLayout<UInt16>.stride
                let buffer = try bufferUploader.allocate(length: byteCount)
                index.array.copyRawBytes(to: buffer.contents, byteCount: byteCount)
                indexBuffer = buffer
                indexFormat = .uint16
            case .uint32:
                let byteCount = index.count * MemoryLayout<UInt32>.stride
                let buffer = try bufferUploader.allocate(length: byteCount)
                index.array.copyRawBytes(to: buffer.contents, byteCount: byteCount)
                indexBuffer = buffer
                indexFormat = .uint32
            default:
                let indexValues = index.float32Values() ?? index.toArray().map { Float($0) }
                var maximum = 0
                for value in indexValues {
                    let intValue = Int(value)
                    if intValue > maximum { maximum = intValue }
                }
                let needsUInt32 = index.array.kind == .uint32 || maximum > 65_535
                if needsUInt32 {
                    var values: [UInt32] = []
                    values.reserveCapacity(index.count)
                    for value in indexValues {
                        values.append(UInt32(Swift.max(0, Int(value))))
                    }
                    indexBuffer = try bufferUploader.upload(values)
                    indexFormat = .uint32
                } else {
                    var values: [UInt16] = []
                    values.reserveCapacity(index.count)
                    for value in indexValues {
                        values.append(UInt16(clamping: Int(value)))
                    }
                    indexBuffer = try bufferUploader.upload(values)
                    indexFormat = .uint16
                }
            }
            indexCount = index.count
        }

        let data = GeometryGPUData(
            vertexBuffer: vertexBuffer,
            indexBuffer: indexBuffer,
            indexFormat: indexFormat,
            vertexCount: vertexCount,
            indexCount: indexCount,
        )
        let byteCost =
            data.vertexBuffer.length
            + (data.indexBuffer?.length ?? 0)
        if let previous = cache[geometry.id] {
            cachedBytes -= previous.byteCost
        }
        cache[geometry.id] = Entry(
            signature: signature,
            data: data,
            owner: geometry,
            lastUse: nextUseClock(),
            byteCost: byteCost,
        )
        cachedBytes += byteCost
        evictIfNeeded(keeping: geometry.id, limit: maximumCacheBytes)
        return data
    }

    func trim(aggressive: Bool = false) {
        for (key, entry) in cache where entry.owner == nil {
            cachedBytes -= entry.byteCost
            cache.removeValue(forKey: key)
        }
        let limit = aggressive ? maximumCacheBytes / 2 : maximumCacheBytes
        evictIfNeeded(keeping: nil, limit: limit)
    }

    private func nextUseClock() -> UInt64 {
        useClock &+= 1
        return useClock
    }

    private func evictIfNeeded(keeping: Int?, limit: Int) {
        guard cachedBytes > limit, cache.count > 1 else { return }
        let candidates =
            cache
            .filter { $0.key != keeping }
            .sorted { $0.value.lastUse < $1.value.lastUse }
        for candidate in candidates where cachedBytes > limit {
            cachedBytes -= candidate.value.byteCost
            cache.removeValue(forKey: candidate.key)
        }
    }

    func invalidateAll() {
        cache.removeAll()
        cachedBytes = 0
    }

    private static func copyComponents(
        _ attribute: any GeometryAttribute,
        components: Int,
        into destination: UnsafeMutablePointer<Float>,
        at offset: Int,
        stride: Int,
        count: Int,
    ) -> Bool {
        guard !attribute.normalized, attribute.count >= count else { return false }
        let itemSize = Swift.min(components, attribute.itemSize)
        guard itemSize > 0 else { return false }
        if let buffer = attribute as? BufferAttribute {
            buffer.array.copyFloat32(
                to: destination.advanced(by: offset),
                stride: buffer.itemSize,
                offset: 0,
                itemSize: itemSize,
                count: count,
                destinationStride: stride,
            )
            return true
        }
        if let interleaved = attribute as? InterleavedBufferAttribute {
            interleaved.data.array.copyFloat32(
                to: destination.advanced(by: offset),
                stride: interleaved.data.stride,
                offset: interleaved.offset,
                itemSize: itemSize,
                count: count,
                destinationStride: stride,
            )
            return true
        }
        return false
    }

    private static func computedNormals(
        geometry: BufferGeometry,
        position: any GeometryAttribute,
    ) -> [Float] {
        let vertexCount = position.count
        var normals = [Float](repeating: 0, count: vertexCount * 3)
        let positionValues = position.float32Values()
        let positionStride = position.itemSize

        func component(_ index: Int, _ axis: Int) -> Float {
            if let positionValues {
                return positionValues[index * positionStride + axis]
            }
            switch axis {
            case 0: return Float(position.getX(index))
            case 1: return Float(position.getY(index))
            default: return Float(position.getZ(index))
            }
        }

        func accumulate(_ a: Int, _ b: Int, _ c: Int) {
            guard a >= 0, b >= 0, c >= 0, a < vertexCount, b < vertexCount, c < vertexCount else {
                return
            }
            let ax = component(a, 0)
            let ay = component(a, 1)
            let az = component(a, 2)
            let bx = component(b, 0)
            let by = component(b, 1)
            let bz = component(b, 2)
            let cx = component(c, 0)
            let cy = component(c, 1)
            let cz = component(c, 2)
            let abx = bx - ax
            let aby = by - ay
            let abz = bz - az
            let acx = cx - ax
            let acy = cy - ay
            let acz = cz - az
            let nx = aby * acz - abz * acy
            let ny = abz * acx - abx * acz
            let nz = abx * acy - aby * acx
            normals[a * 3] += nx
            normals[a * 3 + 1] += ny
            normals[a * 3 + 2] += nz
            normals[b * 3] += nx
            normals[b * 3 + 1] += ny
            normals[b * 3 + 2] += nz
            normals[c * 3] += nx
            normals[c * 3 + 1] += ny
            normals[c * 3 + 2] += nz
        }

        if let index = geometry.index {
            let indexValues = index.float32Values() ?? index.toArray().map { Float($0) }
            var i = 0
            while i + 2 < indexValues.count {
                accumulate(Int(indexValues[i]), Int(indexValues[i + 1]), Int(indexValues[i + 2]))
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
            maximum = Swift.max(maximum, Int(index.array[component]))
        }
        return maximum
    }
}
