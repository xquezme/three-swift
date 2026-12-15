import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath

/// Loads fixed-width `.splat` Gaussian splat files into geometry.
///
/// ```js
/// const loader = new SPLATLoader();
/// const geometry = await loader.loadAsync( 'models/example.splat' );
/// scene.add( new THREE.GaussianSplat( geometry ) );
/// ```
///
/// ```swift
/// let loader = SPLATLoader()
/// let geometry: BufferGeometry = try await loader.loadAsync("models/example.splat")
/// ```
open class SPLATLoader: Loader {
    private static let rowSizeBytes = 32

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a `.splat` file from the given URL.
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
            throw LoaderError("SPLATLoader: Loading produced no geometry for \"\(url)\".")
        }
        return result
    }

    /// Parses fixed-width `.splat` data into Gaussian splat geometry.
    public func parse(_ data: Data) throws -> BufferGeometry {
        guard data.count % Self.rowSizeBytes == 0 else {
            throw LoaderError("SPLATLoader: Invalid .splat byte length.")
        }
        let bytes = [UInt8](data)
        let count = bytes.count / Self.rowSizeBytes
        var centers = [Float](repeating: 0, count: count * 3)
        var covariances = [Float](repeating: 0, count: count * 6)
        var colors = [Float](repeating: 0, count: count * 4)
        for index in 0..<count {
            let row = index * Self.rowSizeBytes
            let i3 = index * 3
            let i4 = index * 4
            centers[i3] = readFloat32(bytes, row)
            centers[i3 + 1] = readFloat32(bytes, row + 4)
            centers[i3 + 2] = readFloat32(bytes, row + 8)
            let sx = readFloat32(bytes, row + 12)
            let sy = readFloat32(bytes, row + 16)
            let sz = readFloat32(bytes, row + 20)
            colors[i4] = Float(bytes[row + 24])
            colors[i4 + 1] = Float(bytes[row + 25])
            colors[i4 + 2] = Float(bytes[row + 26])
            colors[i4 + 3] = Float(bytes[row + 27])
            let qw = (Float(bytes[row + 28]) - 128) / 128
            let qx = (Float(bytes[row + 29]) - 128) / 128
            let qy = (Float(bytes[row + 30]) - 128) / 128
            let qz = (Float(bytes[row + 31]) - 128) / 128
            GaussianSplatUtils.writeCovariance(
                &covariances,
                index * 6,
                sx,
                sy,
                sz,
                qx,
                qy,
                qz,
                qw,
            )
        }
        return try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colors)
    }

    /// Parses splat data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            do {
                let result: BufferGeometry = try parse(data)
                return result
            } catch {
                return nil
            }
        }
        return nil
    }

    private func readFloat32(_ bytes: [UInt8], _ offset: Int) -> Float {
        let bits =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        return Float(floatBits: bits)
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
        fileLoader.setResponseType(.arrayBuffer)
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("SPLATLoader: Expected binary .splat data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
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
