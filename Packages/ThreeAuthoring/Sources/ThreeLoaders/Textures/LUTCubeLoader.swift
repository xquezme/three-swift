import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures

@ThreeMemberwiseInit

/// Result of parsing a `.cube` 3D LUT file.
public struct LUTCubeResult {
    /// The LUT title when present.
    public var title: String?
    /// The cube size along each axis.
    public var size: Int
    /// The minimum input domain.
    public var domainMin: Vector3
    /// The maximum input domain.
    public var domainMax: Vector3
    /// The 3D data texture.
    public var texture3D: Data3DTexture
}

/// Loads Adobe Cube LUT (`.cube`) files.
///
/// ```js
/// const loader = new LUTCubeLoader();
/// const map = await loader.loadAsync( 'luts/Bourbon 64.CUBE' );
/// ```
///
/// ```swift
/// let loader = LUTCubeLoader()
/// let map: LUTCubeResult = try await loader.loadAsync("luts/Bourbon 64.CUBE")
/// ```
open class LUTCubeLoader: Loader {
    /// The texture data type. Use `UnsignedByteType` or `FloatType`.
    public var type: TextureDataType = UnsignedByteType

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the texture data type.
    @discardableResult
    public func setType(_ type: TextureDataType) -> Self {
        self.type = type
        return self
    }

    /// Loads a `.cube` LUT from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((LUTCubeResult) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { result in callback(result) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: LUTCubeResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { value in
                    result = value
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("LUTCubeLoader: No LUT was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses `.cube` text into a 3D LUT.
    open override func parse(_ data: Any) -> Any? {
        guard let input = data as? String else { return nil }
        return try? parse(input)
    }

    public func parse(_ input: String) throws -> LUTCubeResult {
        let title = (input).firstMatch(pattern: "TITLE +\"([^\"]*)\"")?.first
        guard let sizeText = (input).firstMatch(pattern: "LUT_3D_SIZE +(\\d+)")?.first,
            let size = Int(sizeText)
        else {
            throw LoaderError("LUTCubeLoader: Missing LUT_3D_SIZE information")
        }
        let length = size * size * size * 4
        var data = [Float](repeating: 0, count: length)
        var domainMin = Vector3(0, 0, 0)
        var domainMax = Vector3(1, 1, 1)
        if let match = (input).firstMatch(pattern: "DOMAIN_MIN +([\\d.eE+-]+) +([\\d.eE+-]+) +([\\d.eE+-]+)"),
            match.count == 3
        {
            domainMin.set(Float(match[0]) ?? 0, Float(match[1]) ?? 0, Float(match[2]) ?? 0)
        }
        if let match = (input).firstMatch(pattern: "DOMAIN_MAX +([\\d.eE+-]+) +([\\d.eE+-]+) +([\\d.eE+-]+)"),
            match.count == 3
        {
            domainMax.set(Float(match[0]) ?? 0, Float(match[1]) ?? 0, Float(match[2]) ?? 0)
        }
        if domainMin.x > domainMax.x || domainMin.y > domainMax.y || domainMin.z > domainMax.z {
            throw LoaderError("LUTCubeLoader: Invalid input domain")
        }
        let scale: Float = type == UnsignedByteType ? 255 : 1
        let dataPoints = (input).allMatches(pattern: "^([\\d.eE+-]+) +([\\d.eE+-]+) +([\\d.eE+-]+) *$")
        var index = 0
        for match in dataPoints where match.count == 3 {
            guard index + 3 < length else { break }
            data[index] = (Float(match[0]) ?? 0) * scale
            data[index + 1] = (Float(match[1]) ?? 0) * scale
            data[index + 2] = (Float(match[2]) ?? 0) * scale
            data[index + 3] = scale
            index += 4
        }
        let typed =
            type == UnsignedByteType
            ? TypedArray(data, kind: .uint8)
            : TypedArray(data, kind: .float32)
        let texture = Data3DTexture(typed, size, size, size)
        texture.type = type
        texture.magFilter = LinearFilter
        texture.minFilter = LinearFilter
        texture.wrapS = ClampToEdgeWrapping
        texture.wrapT = ClampToEdgeWrapping
        texture.wrapR = ClampToEdgeWrapping
        texture.generateMipmaps = false
        texture.needsUpdate = true
        return LUTCubeResult(
            title: title,
            size: size,
            domainMin: domainMin,
            domainMax: domainMax,
            texture3D: texture,
        )
    }

    private func startLoad(
        _ url: String,
        onLoad: ((LUTCubeResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType(.automatic)
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    let error = LoaderError("LUTCubeLoader: Expected text data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(text))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}

extension String {
    fileprivate func regexMatches(_ pattern: String) -> [[String]] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else {
            return []
        }
        let range = NSRange(self.startIndex..., in: self)
        return regex.matches(in: self, range: range).map { match in
            (0..<match.numberOfRanges).map { index in
                let nsRange = match.range(at: index)
                guard nsRange.location != NSNotFound, let range = Range(nsRange, in: self) else { return "" }
                return String(self[range])
            }
        }
    }
}

extension String {
    fileprivate func firstMatch(pattern: String) -> [String]? {
        (self).regexMatches(pattern).first.map { Array($0.dropFirst()) }
    }
}

extension String {
    fileprivate func allMatches(pattern: String) -> [[String]] {
        (self).regexMatches(pattern).map { Array($0.dropFirst()) }
    }
}
