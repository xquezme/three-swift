import CoreGraphics
import Foundation
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeObjects

/// Uploaded per-instance buffers and draw count for one `InstancedMesh`.
struct InstancedMeshGPUData {
    let matrixBuffer: MetalBufferHandle
    let colorBuffer: MetalBufferHandle?
    let count: Int
}

/// Uploaded pooled per-instance buffers for one `BatchedMesh`.
struct BatchedMeshGPUData {
    let matrixBuffer: MetalBufferHandle
    let colorBuffer: MetalBufferHandle?
}

/// Uploads and caches per-instance attribute buffers for instanced and batched meshes.
///
/// Matrix buffers hold column-major `float4x4` values with a 64-byte stride per instance. Color
/// buffers hold RGBA values with a 16-byte stride per instance. Entries refresh when the source
/// attribute or texture version changes and the cached buffer is replaced.
final class InstanceBufferCache {
    private struct AttributeSignature: Equatable, Sendable {
        let object: ObjectIdentifier
        let version: Int
        let length: Int
        let capacity: Int
        let itemSize: Int
    }
    private final class AttributeEntry {
        let signature: AttributeSignature
        let buffer: MetalBufferHandle
        weak var owner: InstancedBufferAttribute?
        var lastUsedFrame: UInt64

        init(
            signature: AttributeSignature,
            buffer: MetalBufferHandle,
            owner: InstancedBufferAttribute,
            lastUsedFrame: UInt64,
        ) {
            self.signature = signature
            self.buffer = buffer
            self.owner = owner
            self.lastUsedFrame = lastUsedFrame
        }
    }

    private struct BatchedSignature: Equatable, Sendable {
        let matrixVersion: Int
        let matrixLength: Int
        let colorVersion: Int
        let colorLength: Int
        let hasColors: Bool
    }
    private final class BatchedEntry {
        let signature: BatchedSignature
        let data: BatchedMeshGPUData
        weak var owner: BatchedMesh?
        var lastUsedFrame: UInt64

        init(
            signature: BatchedSignature,
            data: BatchedMeshGPUData,
            owner: BatchedMesh,
            lastUsedFrame: UInt64,
        ) {
            self.signature = signature
            self.data = data
            self.owner = owner
            self.lastUsedFrame = lastUsedFrame
        }
    }

    private let bufferPool: BufferPool
    private var instancedMatrices: [ObjectIdentifier: AttributeEntry] = [:]
    private var instancedColors: [ObjectIdentifier: AttributeEntry] = [:]
    private var batched: [ObjectIdentifier: BatchedEntry] = [:]

    init(bufferPool: BufferPool) {
        self.bufferPool = bufferPool
    }

    var cachedCount: Int {
        instancedMatrices.count + instancedColors.count + batched.count
    }

    func instancedMeshData(_ mesh: InstancedMesh) throws -> InstancedMeshGPUData? {
        let matrixAttribute = mesh.instanceMatrix
        let matrixCapacity = matrixAttribute.array.length / 16
        let count = Swift.min(Swift.max(0, mesh.count), matrixCapacity)
        guard count > 0 else { return nil }
        let matrixBuffer = try instancedMatrixBuffer(matrixAttribute, capacity: matrixCapacity)
        var colorBuffer: MetalBufferHandle?
        if let colorAttribute = mesh.instanceColor, colorAttribute.itemSize >= 3 {
            colorBuffer = try instancedColorBuffer(colorAttribute, capacity: matrixCapacity)
        }
        return InstancedMeshGPUData(matrixBuffer: matrixBuffer, colorBuffer: colorBuffer, count: count)
    }

    func batchedMeshData(_ mesh: BatchedMesh) throws -> BatchedMeshGPUData? {
        let renderData = mesh.renderData
        guard let matrices = renderData.matrices, matrices.length > 0 else { return nil }
        let key = ObjectIdentifier(mesh)
        let signature = BatchedSignature(
            matrixVersion: renderData.matricesVersion,
            matrixLength: matrices.length,
            colorVersion: renderData.colorsVersion,
            colorLength: renderData.colors?.length ?? 0,
            hasColors: renderData.hasColors,
        )
        if let entry = batched[key], entry.signature == signature {
            entry.lastUsedFrame = bufferPool.frameID
            return entry.data
        }
        if let previous = batched[key] {
            bufferPool.release(previous.data.matrixBuffer, lastUsedFrame: previous.lastUsedFrame)
            if let colorBuffer = previous.data.colorBuffer {
                bufferPool.release(colorBuffer, lastUsedFrame: previous.lastUsedFrame)
            }
        }
        let matrixBuffer = try acquireFloatBuffer(from: matrices, count: matrices.length)
        var colorBuffer: MetalBufferHandle?
        if renderData.hasColors, let colors = renderData.colors, colors.length > 0 {
            colorBuffer = try acquireFloatBuffer(from: colors, count: colors.length)
        }
        let data = BatchedMeshGPUData(matrixBuffer: matrixBuffer, colorBuffer: colorBuffer)
        batched[key] = BatchedEntry(
            signature: signature,
            data: data,
            owner: mesh,
            lastUsedFrame: bufferPool.frameID,
        )
        return data
    }

    func trim() {
        for (key, entry) in instancedMatrices where entry.owner == nil {
            bufferPool.release(entry.buffer, lastUsedFrame: entry.lastUsedFrame)
            instancedMatrices.removeValue(forKey: key)
        }
        for (key, entry) in instancedColors where entry.owner == nil {
            bufferPool.release(entry.buffer, lastUsedFrame: entry.lastUsedFrame)
            instancedColors.removeValue(forKey: key)
        }
        for (key, entry) in batched where entry.owner == nil {
            bufferPool.release(entry.data.matrixBuffer, lastUsedFrame: entry.lastUsedFrame)
            if let colorBuffer = entry.data.colorBuffer {
                bufferPool.release(colorBuffer, lastUsedFrame: entry.lastUsedFrame)
            }
            batched.removeValue(forKey: key)
        }
    }

    func invalidateAll() {
        for entry in instancedMatrices.values {
            bufferPool.release(entry.buffer, lastUsedFrame: entry.lastUsedFrame)
        }
        for entry in instancedColors.values {
            bufferPool.release(entry.buffer, lastUsedFrame: entry.lastUsedFrame)
        }
        for entry in batched.values {
            bufferPool.release(entry.data.matrixBuffer, lastUsedFrame: entry.lastUsedFrame)
            if let colorBuffer = entry.data.colorBuffer {
                bufferPool.release(colorBuffer, lastUsedFrame: entry.lastUsedFrame)
            }
        }
        instancedMatrices.removeAll()
        instancedColors.removeAll()
        batched.removeAll()
    }

    private func instancedMatrixBuffer(
        _ attribute: InstancedBufferAttribute,
        capacity: Int,
    ) throws -> MetalBufferHandle {
        let key = ObjectIdentifier(attribute)
        let signature = AttributeSignature(
            object: key,
            version: attribute.version,
            length: attribute.array.length,
            capacity: capacity,
            itemSize: attribute.itemSize,
        )
        if let entry = instancedMatrices[key], entry.signature == signature {
            entry.lastUsedFrame = bufferPool.frameID
            return entry.buffer
        }
        if let previous = instancedMatrices[key] {
            bufferPool.release(previous.buffer, lastUsedFrame: previous.lastUsedFrame)
        }
        let buffer = try acquireFloatBuffer(from: attribute.array, count: attribute.array.length)
        instancedMatrices[key] = AttributeEntry(
            signature: signature,
            buffer: buffer,
            owner: attribute,
            lastUsedFrame: bufferPool.frameID,
        )
        return buffer
    }

    private func instancedColorBuffer(
        _ attribute: InstancedBufferAttribute,
        capacity: Int,
    ) throws -> MetalBufferHandle {
        let key = ObjectIdentifier(attribute)
        let signature = AttributeSignature(
            object: key,
            version: attribute.version,
            length: attribute.array.length,
            capacity: capacity,
            itemSize: attribute.itemSize,
        )
        if let entry = instancedColors[key], entry.signature == signature {
            entry.lastUsedFrame = bufferPool.frameID
            return entry.buffer
        }
        if let previous = instancedColors[key] {
            bufferPool.release(previous.buffer, lastUsedFrame: previous.lastUsedFrame)
        }
        let buffer = try bufferPool.acquire(length: capacity * 4 * MemoryLayout<Float>.stride)
        let values = buffer.contents.bindMemory(to: Float.self, capacity: capacity * 4)
        for index in 0..<(capacity * 4) {
            values[index] = 1
        }
        let available = Swift.min(capacity, attribute.count)
        let rawValues = attribute.float32Values(limit: available)
        let sourceStride = attribute.itemSize
        for index in 0..<available {
            let base = index * 4
            if let rawValues {
                let source = index * sourceStride
                values[base] = rawValues[source]
                values[base + 1] = rawValues[source + 1]
                values[base + 2] = rawValues[source + 2]
            } else {
                values[base] = Float(attribute.getX(index))
                values[base + 1] = Float(attribute.getY(index))
                values[base + 2] = Float(attribute.getZ(index))
            }
        }
        instancedColors[key] = AttributeEntry(
            signature: signature,
            buffer: buffer,
            owner: attribute,
            lastUsedFrame: bufferPool.frameID,
        )
        return buffer
    }

    private func acquireFloatBuffer(from array: TypedArray, count: Int) throws -> MetalBufferHandle {
        guard count > 0 else { throw MetalRenderError.bufferCreation }
        let buffer = try bufferPool.acquire(length: count * MemoryLayout<Float>.stride)
        array.copyFloat32(
            to: buffer.contents.bindMemory(to: Float.self, capacity: count),
            count: count,
        )
        return buffer
    }
}
