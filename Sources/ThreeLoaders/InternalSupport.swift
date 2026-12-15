import Foundation
import ThreeCore
import ThreeMath

/// An error raised while loading or parsing an asset.
///
/// Three.js reports loader failures as `Error` instances with a message. This
/// value type keeps the same message-oriented behaviour while remaining
/// `Sendable` across loader tasks.
///
/// ```js
/// loader.load( 'missing.json', onLoad, onProgress, ( error ) => console.error( error.message ) );
/// ```
///
/// ```swift
/// loader.load("missing.json", onLoad, onProgress: nil) { error in
///     print(error.localizedDescription)
/// }
/// ```
public struct LoaderError: Error, LocalizedError, Sendable, Equatable {
    /// The human-readable error message.
    public let message: String

    /// Creates a loader error with the given message.
    public init(_ message: String) {
        self.message = message
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

func loaderJSONFloat(_ value: Any?) -> Float? {
    switch value {
    case let value as Float:
        return value
    case let value as Double:
        return Float(value)
    case let value as Int:
        return Float(value)
    case let value as NSNumber:
        return value.floatValue
    default:
        return nil
    }
}

func loaderJSONDouble(_ value: Any?) -> Double? {
    switch value {
    case let value as Double:
        return value
    case let value as Float:
        return Double(value)
    case let value as Int:
        return Double(value)
    case let value as NSNumber:
        return value.doubleValue
    default:
        return nil
    }
}

func loaderJSONInt(_ value: Any?) -> Int? {
    switch value {
    case let value as Int:
        return value
    case let value as NSNumber:
        return value.intValue
    case let value as Float:
        return Int(value)
    case let value as Double:
        return Int(value)
    default:
        return nil
    }
}

func loaderJSONBool(_ value: Any?) -> Bool? {
    switch value {
    case let value as Bool:
        return value
    case let value as Int:
        return value != 0
    case let value as NSNumber:
        return value.boolValue
    default:
        return nil
    }
}

func loaderJSONString(_ value: Any?) -> String? {
    value as? String
}

func loaderJSONFloats(_ value: Any?) -> [Float]? {
    guard let array = value as? [Any] else {
        if let values = value as? [Float] { return values }
        if let values = value as? [Double] { return values.map { Float($0) } }
        return nil
    }
    var result: [Float] = []
    result.reserveCapacity(array.count)
    for item in array {
        guard let number = loaderJSONFloat(item) else { return nil }
        result.append(number)
    }
    return result
}

func loaderJSONInts(_ value: Any?) -> [Int]? {
    guard let array = value as? [Any] else {
        if let values = value as? [Int] { return values }
        return nil
    }
    var result: [Int] = []
    result.reserveCapacity(array.count)
    for item in array {
        guard let number = loaderJSONInt(item) else { return nil }
        result.append(number)
    }
    return result
}

func loaderJSONDictionary(_ value: Any?) -> [String: Any]? {
    value as? [String: Any]
}

func loaderTypedArrayKind(_ name: String?) -> MathUtils.TypedArrayKind? {
    switch name {
    case "Float32Array":
        return .float32
    case "Uint32Array":
        return .uint32
    case "Uint16Array":
        return .uint16
    case "Uint8Array":
        return .uint8
    case "Uint8ClampedArray":
        return .uint8Clamped
    case "Int32Array":
        return .int32
    case "Int16Array":
        return .int16
    case "Int8Array":
        return .int8
    default:
        return nil
    }
}

func loaderElementSize(_ kind: MathUtils.TypedArrayKind) -> Int {
    switch kind {
    case .float32, .uint32, .int32:
        return 4
    case .uint16, .int16:
        return 2
    case .uint8, .uint8Clamped, .int8:
        return 1
    }
}

func loaderTypedArrayFromJSON(_ json: [String: Any], defaultKind: MathUtils.TypedArrayKind = .float32) -> TypedArray? {
    let kind = loaderTypedArrayKind(json["type"] as? String) ?? defaultKind
    guard let values = loaderJSONFloats(json["array"]) else { return nil }
    return TypedArray(values, kind: kind)
}

func loaderTypedArrayFromWords(_ words: [UInt32], kind: MathUtils.TypedArrayKind) -> TypedArray {
    var bytes: [UInt8] = []
    bytes.reserveCapacity(words.count * 4)
    for word in words {
        bytes.append(UInt8(truncatingIfNeeded: word))
        bytes.append(UInt8(truncatingIfNeeded: word >> 8))
        bytes.append(UInt8(truncatingIfNeeded: word >> 16))
        bytes.append(UInt8(truncatingIfNeeded: word >> 24))
    }

    let elementSize = loaderElementSize(kind)
    let count = bytes.count / elementSize
    var values = [Float](repeating: 0, count: count)
    for index in 0..<count {
        let offset = index * elementSize
        switch kind {
        case .float32:
            let raw = UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            values[index] = Float(bitPattern: raw)
        case .uint32:
            let raw = UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            values[index] = Float(raw)
        case .int32:
            let raw = UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            values[index] = Float(Int32(bitPattern: raw))
        case .uint16:
            values[index] = Float(UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8))
        case .int16:
            let raw = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
            values[index] = Float(Int16(bitPattern: raw))
        case .uint8, .uint8Clamped:
            values[index] = Float(bytes[offset])
        case .int8:
            values[index] = Float(Int8(bitPattern: bytes[offset]))
        }
    }
    return TypedArray(values, kind: kind)
}


struct FetchedResource: Sendable {
    let data: Data
    let expectedLength: Int?
}

enum LoaderNetworking {
    static func url(from resolved: String) -> URL? {
        if resolved.hasPrefix("file://") {
            if let url = URL(string: resolved) {
                return url
            }
            return URL(fileURLWithPath: String(resolved.dropFirst("file://".count)))
        }
        if resolved.contains("://") {
            return URL(string: resolved)
        }
        return URL(fileURLWithPath: resolved)
    }

    nonisolated static func fetchData(
        _ url: URL,
        requestHeader: [String: String],
        withCredentials: Bool,
        cache: String,
        priority: String
    ) async throws -> FetchedResource {
        if url.isFileURL {
            do {
                let data = try Data(contentsOf: url)
                return FetchedResource(data: data, expectedLength: data.count)
            } catch {
                throw LoaderError("FileLoader: Unable to read \(url.path): \(error.localizedDescription)")
            }
        }

        var request = URLRequest(url: url)
        for (name, value) in requestHeader {
            request.setValue(value, forHTTPHeaderField: name)
        }
        request.cachePolicy = cachePolicy(for: cache)
        _ = withCredentials
        _ = priority

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw LoaderError("FileLoader: Request for \(url.absoluteString) failed: \(error.localizedDescription)")
        }

        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                let headerLength = httpResponse.value(forHTTPHeaderField: "X-File-Size")
                    ?? httpResponse.value(forHTTPHeaderField: "Content-Length")
                _ = headerLength
                throw LoaderError(
                    "FileLoader: Request for \(url.absoluteString) responded with \(httpResponse.statusCode)."
                )
            }
            let headerLength = httpResponse.value(forHTTPHeaderField: "X-File-Size")
                ?? httpResponse.value(forHTTPHeaderField: "Content-Length")
            let expected = headerLength.flatMap { Int($0) }
                ?? (response.expectedContentLength > 0 ? Int(response.expectedContentLength) : nil)
            return FetchedResource(data: data, expectedLength: expected)
        }

        let expected = response.expectedContentLength > 0 ? Int(response.expectedContentLength) : nil
        return FetchedResource(data: data, expectedLength: expected)
    }

    private nonisolated static func cachePolicy(for mode: String) -> URLRequest.CachePolicy {
        switch mode {
        case "no-store", "no-cache":
            return .reloadIgnoringLocalCacheData
        case "reload":
            return .reloadIgnoringLocalAndRemoteCacheData
        case "force-cache":
            return .returnCacheDataElseLoad
        default:
            return .useProtocolCachePolicy
        }
    }
}
