import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath

/// A loader for XYZ point cloud files.
///
/// Supports `XYZ` point layouts and `XYZRGB` point-and-color layouts.
///
/// ```js
/// const loader = new XYZLoader();
/// const geometry = await loader.loadAsync( 'models/xyz/helix_201.xyz' );
/// ```
///
/// ```swift
/// let loader = XYZLoader()
/// let geometry: BufferGeometry = try await loader.loadAsync("models/xyz/helix_201.xyz")
/// ```
open class XYZLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads an XYZ file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { geometry in callback(geometry) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads an XYZ file asynchronously.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: BufferGeometry?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { geometry in
                    result = geometry
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("XYZLoader: No geometry was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses XYZ text into a point cloud geometry.
    open override func parse(_ data: Any) -> Any? {
        guard let text = data as? String else { return nil }
        return parse(text)
    }

    public func parse(_ text: String) -> BufferGeometry {
        var vertices: [Float] = []
        var colors: [Float] = []
        var color = Color()
        for rawLine in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.first == "#" { continue }
            let values = line.split(whereSeparator: { $0.isWhitespace })
            if values.count == 3 {
                for value in values {
                    vertices.append(Float(Double(value) ?? 0))
                }
            } else if values.count == 6 {
                for value in values.prefix(3) {
                    vertices.append(Float(Double(value) ?? 0))
                }
                let r = (Float(Double(values[3]) ?? 0)) / 255
                let g = (Float(Double(values[4]) ?? 0)) / 255
                let b = (Float(Double(values[5]) ?? 0)) / 255
                color.setRGB(r, g, b, SRGBColorSpace)
                colors.append(color.r)
                colors.append(color.g)
                colors.append(color.b)
            }
        }
        let geometry = BufferGeometry()
        geometry.setAttribute(.position, Float32BufferAttribute(vertices, 3))
        if !colors.isEmpty {
            geometry.setAttribute(.color, Float32BufferAttribute(colors, 3))
        }
        return geometry
    }

    private func startLoad(
        _ url: String,
        onLoad: ((BufferGeometry) -> Void)?,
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
                    let error = LoaderError("XYZLoader: Expected text data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                onLoad?(self.parse(text))
            },
            onProgress,
            onError,
        )
    }
}
