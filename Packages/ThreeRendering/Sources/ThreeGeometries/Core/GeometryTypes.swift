import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A contiguous range of vertices or indices assigned to one material.
///
/// ```js
/// geometry.addGroup( 0, 6, 0 );
/// geometry.addGroup( 6, 6, 1 );
/// ```
///
/// ```swift
/// geometry.addGroup(0, 6, 0)
/// geometry.addGroup(6, 6, 1)
/// ```
@ThreeMemberwiseInit
public struct GeometryGroup: Sendable, Equatable, Hashable {
    /// The first element in this draw call.
    public var start: Int

    /// The number of vertices or indices in this draw call.
    public var count: Int

    /// The material array index used for this group.
    @ThreeInit(default: 0)
    public var materialIndex: Int
}

/// The draw mode for triangles.
public let TrianglesDrawMode: Int = 0

/// The draw mode for a triangle strip.
public let TriangleStripDrawMode: Int = 1

/// The draw mode for a triangle fan.
public let TriangleFanDrawMode: Int = 2

/// The active range of a geometry to render.
///
/// ```js
/// geometry.setDrawRange( 0, 12 );
/// ```
///
/// ```swift
/// geometry.setDrawRange(0, 12)
/// ```
///
/// ```js
/// geometry.setDrawRange( 0, 3 );
/// ```
///
/// ```swift
/// geometry.setDrawRange(0, 3)
/// ```
@ThreeMemberwiseInit
public struct DrawRange: Sendable, Equatable, Hashable {
    /// The first vertex or index to render.
    @ThreeInit(default: 0)
    public var start: Int

    /// The number of vertices or indices to render. The default is infinity.
    @ThreeInit(default: Float.infinity)
    public var count: Float
}

/// A buffer attribute stored in a geometry attribute dictionary.
///
/// Both `BufferAttribute` and `InterleavedBufferAttribute` conform to this protocol.
public protocol GeometryAttribute: AnyObject {
    /// The name of the attribute.
    var name: String { get set }

    /// The number of values associated with each vertex.
    var itemSize: Int { get }

    /// The number of items stored in the attribute.
    var count: Int { get }

    /// Whether integer data is normalized.
    var normalized: Bool { get }

    /// The typed array backing the attribute.
    var array: TypedArray { get }

    /// Indicates the attribute data needs to be uploaded to the GPU.
    var needsUpdate: Bool { get set }

    /// Returns the x component of the vector at the given index.
    func getX(_ index: Int) -> Float

    /// Returns the y component of the vector at the given index.
    func getY(_ index: Int) -> Float

    /// Returns the z component of the vector at the given index.
    func getZ(_ index: Int) -> Float

    /// Returns the w component of the vector at the given index.
    func getW(_ index: Int) -> Float

    /// Returns a standalone buffer attribute with copied values.
    func clone() -> BufferAttribute

    /// Serializes the attribute into a JSON-compatible dictionary.
    func toJSON() -> [String: Any]
}

extension BufferAttribute: GeometryAttribute {}
extension InterleavedBufferAttribute: GeometryAttribute {}

extension Vector3 {
    func vectorComponent(axis: Int) -> Float {
        switch axis {
        case 0:
            return self.x
        case 1:
            return self.y
        case 2:
            return self.z
        default:
            return 0
        }
    }
}

extension Float {
    func jsRound() -> Float {
        (self + 0.5).rounded(.down)
    }
}

extension Array where Element == Int {
    func indexNeedsUint32() -> Bool {
        for value in self.reversed() where value >= 65535 {
            return true
        }
        return false
    }
}

extension MathUtils.TypedArrayKind {
    func typedArrayConstructorName() -> String {
        switch self {
        case .float32:
            return "Float32Array"
        case .float64:
            return "Float64Array"
        case .uint32:
            return "Uint32Array"
        case .uint16:
            return "Uint16Array"
        case .uint8:
            return "Uint8Array"
        case .uint8Clamped:
            return "Uint8ClampedArray"
        case .int32:
            return "Int32Array"
        case .int16:
            return "Int16Array"
        case .int8:
            return "Int8Array"
        }
    }
}

extension GeometryAttribute {
    /// Copies the attribute components as native Float32 values in one storage read.
    @_spi(ThreeSwiftInternal) public func float32Values(limit: Int? = nil) -> [Float]? {
        guard !normalized else { return nil }
        if let buffer = self as? BufferAttribute {
            let count = Swift.min(limit ?? buffer.count, buffer.count)
            return buffer.array.float32Array(itemSize: buffer.itemSize, count: count)
        }
        if let interleaved = self as? InterleavedBufferAttribute {
            let count = Swift.min(limit ?? interleaved.count, interleaved.count)
            return interleaved.data.array.float32Array(
                stride: interleaved.data.stride,
                offset: interleaved.offset,
                itemSize: interleaved.itemSize,
                count: count,
            )
        }
        return nil
    }
}

enum GeometryTypesSupport: Sendable {
    static func setVectorComponent(_ vector: inout Vector3, axis: Int, value: Float) {
        switch axis {
        case 0:
            vector.x = value
        case 1:
            vector.y = value
        case 2:
            vector.z = value
        default:
            break
        }
    }
    static func readableAttribute(_ attribute: any GeometryAttribute) -> (any BufferAttributeReadable)? {
        if let attribute = attribute as? BufferAttribute {
            return attribute
        }
        if let attribute = attribute as? InterleavedBufferAttribute {
            return attribute
        }
        return nil
    }
}
