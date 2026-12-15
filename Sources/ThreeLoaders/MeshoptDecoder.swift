import Foundation

/// Errors thrown while decoding meshoptimizer buffers.
public enum MeshoptDecoderError: Error, LocalizedError, Sendable, Equatable {
    /// The meshoptimizer decoder is not available in this build.
    case decoderUnavailable
    /// The decode mode is not recognized.
    case unsupportedMode(String)
    /// The compressed buffer data is malformed.
    case malformedData(String)

    /// A human-readable description of the error.
    public var message: String {
        switch self {
        case .decoderUnavailable:
            return "MeshoptDecoder: Meshoptimizer decoding is unavailable in this build."
        case .unsupportedMode(let mode):
            return "MeshoptDecoder: Unsupported decode mode \"\(mode)\"."
        case .malformedData(let detail):
            return "MeshoptDecoder: Malformed buffer data: \(detail)"
        }
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

/// Decoder for meshoptimizer-compressed glTF buffers.
///
/// `EXT_meshopt_compression` buffer views are decoded through this decoder when
/// one is supplied to `GLTFLoader`. The current codec module does not include a
/// meshoptimizer decoder, so `supported` is `false` and decode calls report
/// `MeshoptDecoderError.decoderUnavailable`.
///
/// ```js
/// loader.setMeshoptDecoder( MeshoptDecoder );
/// ```
///
/// ```swift
/// loader.setMeshoptDecoder(MeshoptDecoder.shared)
/// ```
@MainActor
public final class MeshoptDecoder {
    /// The shared decoder instance.
    public static let shared = MeshoptDecoder()

    /// Whether meshoptimizer decoding is supported.
    public var supported: Bool { false }

    /// Creates a new decoder.
    public init() {}

    /// Resolves when the decoder is ready.
    ///
    /// ```js
    /// await MeshoptDecoder.ready;
    /// ```
    ///
    /// ```swift
    /// try await MeshoptDecoder().ready()
    /// ```
    public func ready() async throws {
        throw MeshoptDecoderError.decoderUnavailable
    }

    /// Decodes a vertex attribute buffer.
    ///
    /// ```js
    /// MeshoptDecoder.decodeVertexBuffer( target, count, size, source, filter );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeVertexBuffer(target: &target, count: count, size: size, source: source, filter: "NONE")
    /// ```
    public func decodeVertexBuffer(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data,
        filter: String = "NONE"
    ) throws {
        _ = (target, count, size, source, filter)
        throw MeshoptDecoderError.decoderUnavailable
    }

    /// Decodes an index buffer.
    ///
    /// ```js
    /// MeshoptDecoder.decodeIndexBuffer( target, count, size, source );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeIndexBuffer(target: &target, count: count, size: size, source: source)
    /// ```
    public func decodeIndexBuffer(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data
    ) throws {
        _ = (target, count, size, source)
        throw MeshoptDecoderError.decoderUnavailable
    }

    /// Decodes an index sequence.
    ///
    /// ```js
    /// MeshoptDecoder.decodeIndexSequence( target, count, size, source );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeIndexSequence(target: &target, count: count, size: size, source: source)
    /// ```
    public func decodeIndexSequence(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data
    ) throws {
        _ = (target, count, size, source)
        throw MeshoptDecoderError.decoderUnavailable
    }

    /// Decodes a glTF buffer using a mode name and optional filter.
    ///
    /// ```js
    /// MeshoptDecoder.decodeGltfBuffer( target, count, size, source, mode, filter );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeGltfBuffer(target: &target, count: count, size: size, source: source, mode: "ATTRIBUTES", filter: "NONE")
    /// ```
    public func decodeGltfBuffer(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data,
        mode: String,
        filter: String = "NONE"
    ) throws {
        switch mode {
        case "ATTRIBUTES":
            try decodeVertexBuffer(
                target: &target,
                count: count,
                size: size,
                source: source,
                filter: filter
            )
        case "TRIANGLES":
            try decodeIndexBuffer(target: &target, count: count, size: size, source: source)
        case "INDICES":
            try decodeIndexSequence(target: &target, count: count, size: size, source: source)
        default:
            throw MeshoptDecoderError.unsupportedMode(mode)
        }
    }

    /// Decodes a glTF buffer and returns the decoded bytes.
    ///
    /// ```js
    /// const bytes = await MeshoptDecoder.decodeGltfBufferAsync( count, size, source, mode, filter );
    /// ```
    ///
    /// ```swift
    /// let bytes = try decoder.decodeGltfBuffer(count: count, size: size, source: source, mode: "ATTRIBUTES")
    /// ```
    public func decodeGltfBuffer(
        count: Int,
        size: Int,
        source: Data,
        mode: String,
        filter: String = "NONE"
    ) throws -> [UInt8] {
        var target = [UInt8](repeating: 0, count: count * size)
        try decodeGltfBuffer(
            target: &target,
            count: count,
            size: size,
            source: source,
            mode: mode,
            filter: filter
        )
        return target
    }
}
