import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
import ThreeTextures

@ThreeMemberwiseInit

/// Result of parsing a 3DL LUT file.
public struct LUT3dlResult {
    /// The grid size.
    public var size: Int
    /// The 3D data texture.
    public var texture3D: Data3DTexture
}

/// Loads 3DL LUT files.
///
/// ```js
/// const loader = new LUT3dlLoader();
/// const map = await loader.loadAsync( 'luts/Presetpro-Cinematic.3dl' );
/// ```
///
/// ```swift
/// let loader = LUT3dlLoader()
/// let map: LUT3dlResult = try await loader.loadAsync("luts/Presetpro-Cinematic.3dl")
/// ```
open class LUT3dlLoader: Loader {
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

    /// Loads a 3DL LUT from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((LUT3dlResult) -> Void)? = nil,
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
        var result: LUT3dlResult?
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
            throw LoaderError("LUT3dlLoader: No LUT was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses 3DL text into a 3D LUT.
    open override func parse(_ data: Any) -> Any? {
        guard let input = data as? String else { return nil }
        return try? parse(input)
    }

    public func parse(_ input: String) throws -> LUT3dlResult {
        guard let gridText = (input).firstMatch3dl(pattern: "^[\\d ]+$")?.first else {
            throw LoaderError("LUT3dlLoader: Missing grid information")
        }
        let gridLines = gridText.split(whereSeparator: \.isWhitespace).compactMap { Int($0) }
        guard gridLines.count >= 2 else {
            throw LoaderError("LUT3dlLoader: Missing grid information")
        }
        let gridStep = gridLines[1] - gridLines[0]
        let size = gridLines.count
        let sizeSq = size * size
        if gridLines.count > 2 {
            for index in 2..<gridLines.count where gridStep != gridLines[index] - gridLines[index - 1] {
                throw LoaderError("LUT3dlLoader: Inconsistent grid size")
            }
        }
        var dataFloat = [Float](repeating: 0, count: size * size * size * 4)
        var maxValue: Float = 0
        let points = (input).allMatches3dl(pattern: "^([\\d.eE+-]+) +([\\d.eE+-]+) +([\\d.eE+-]+) *$")
        var pointIndex = 0
        for match in points where match.count == 3 {
            let r = Float(match[0]) ?? 0
            let g = Float(match[1]) ?? 0
            let b = Float(match[2]) ?? 0
            maxValue = Swift.max(maxValue, r, g, b)
            let bLayer = pointIndex % size
            let gLayer = (pointIndex / size) % size
            let rLayer = (pointIndex / sizeSq) % size
            let destination = (bLayer * sizeSq + gLayer * size + rLayer) * 4
            if destination + 2 < dataFloat.count {
                dataFloat[destination] = r
                dataFloat[destination + 1] = g
                dataFloat[destination + 2] = b
            }
            pointIndex += 1
        }
        let bits = Swift.max(0, Int(Foundation.ceil(log2(Double(maxValue)))))
        let maxBitValue = Float(Foundation.pow(2.0, Double(bits)))
        let scale: Float = type == UnsignedByteType ? 255 : 1
        var data = dataFloat
        for index in stride(from: 0, to: data.count, by: 4) {
            data[index] = dataFloat[index] / maxBitValue * scale
            data[index + 1] = dataFloat[index + 1] / maxBitValue * scale
            data[index + 2] = dataFloat[index + 2] / maxBitValue * scale
            data[index + 3] = scale
        }
        let typed =
            type == UnsignedByteType
            ? TypedArray(data, kind: .uint8)
            : TypedArray(data, kind: .float32)
        let texture = Data3DTexture(typed, size, size, size)
        texture.format = RGBAFormat
        texture.type = type
        texture.magFilter = LinearFilter
        texture.minFilter = LinearFilter
        texture.wrapS = ClampToEdgeWrapping
        texture.wrapT = ClampToEdgeWrapping
        texture.wrapR = ClampToEdgeWrapping
        texture.generateMipmaps = false
        texture.needsUpdate = true
        return LUT3dlResult(size: size, texture3D: texture)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((LUT3dlResult) -> Void)?,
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
                    let error = LoaderError("LUT3dlLoader: Expected text data for \"\(url)\".")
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
    fileprivate func regexMatches3dl(_ pattern: String) -> [[String]] {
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
    fileprivate func firstMatch3dl(pattern: String) -> [String]? {
        (self).regexMatches3dl(pattern).first
    }
}

extension String {
    fileprivate func allMatches3dl(pattern: String) -> [[String]] {
        (self).regexMatches3dl(pattern).map { Array($0.dropFirst()) }
    }
}
