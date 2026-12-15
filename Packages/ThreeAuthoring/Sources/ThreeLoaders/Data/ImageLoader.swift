import CoreGraphics
import Foundation
import ImageIO
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeTextures

/// Loads images from URLs or local files and decodes them into `ImageSource` values.
///
/// The browser `HTMLImageElement` pathway is replaced with `ImageIO` and
/// `CoreGraphics`. The loaded image is an `ImageSource` wrapping a `CGImage`.
///
/// ```js
/// const loader = new THREE.ImageLoader();
/// const image = await loader.loadAsync( 'image.png' );
/// ```
///
/// ```swift
/// let loader = ImageLoader()
/// let image: ImageSource = try await loader.loadAsync("image.png")
/// ```
open class ImageLoader: Loader {
    private struct PendingRequest {
        let onLoad: ((ImageSource) -> Void)?
        let onError: ((Error) -> Void)?
    }

    private let store = LoaderRequestStore<String, PendingRequest>()

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading the image at the given URL.
    ///
    /// Progress events are not supported by `ImageLoader`, matching Three.js.
    ///
    /// ```js
    /// loader.load( 'image.png', ( image ) => console.log( image.width ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { image in
    ///     print(image.size.width)
    /// }
    /// ```
    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { image in callback(image) } },
            onError: onError,
        )
    }

    /// Starts loading the image at the given URL and delivers an `ImageSource`.
    ///
    /// ```js
    /// loader.load( 'image.png', ( image ) => console.log( image ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { image in
    ///     print(image.size.width, image.size.height)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((ImageSource) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onError: onError)
    }

    /// Loads the image at the given URL asynchronously.
    ///
    /// ```js
    /// const image = await loader.loadAsync( 'image.png' );
    /// ```
    ///
    /// ```swift
    /// let image: ImageSource = try await loader.loadAsync("image.png")
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadImageAsync(url, onProgress: onProgress)
    }

    func loadImageAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> ImageSource {
        var result: ImageSource?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { image in
                    result = image
                    continuation.resume()
                },
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("ImageLoader: No image was decoded for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((ImageSource) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        let cacheKey = "image:\(resolved)"

        if let cached = Cache.get(cacheKey, as: ImageSource.self) {
            manager.itemStart(resolved)
            let loadManager = manager
            nonisolated(unsafe) let loadHandler = onLoad
            Task { @MainActor in
                loadHandler?(cached)
                loadManager.itemEnd(resolved)
            }
            return
        }

        let request = PendingRequest(onLoad: onLoad, onError: onError)
        guard store.enqueue(request, for: resolved) else { return }
        manager.itemStart(resolved)

        guard let resourceURL = LoaderNetworking.url(from: resolved) else {
            finishFailure(
                resolved: resolved,
                error: LoaderError("ImageLoader: Invalid URL \"\(resolved)\"."),
            )
            return
        }

        let headers = requestHeader
        let withCredentials = withCredentials
        let cacheMode = cache
        let priority = priority
        let manager = self.manager
        nonisolated(unsafe) let loader = self
        let loadManager = manager

        let task = Task { @MainActor in
            do {
                let fetched = try await LoaderNetworking.fetchData(
                    resourceURL,
                    requestHeader: headers,
                    withCredentials: withCredentials,
                    cache: cacheMode,
                    priority: priority,
                )
                let image = try await ImageLoader.decodeImageSourceAsync(data: fetched.data)
                Cache.add(cacheKey, image)
                loader.store.removeTask(for: resolved)
                let callbacks = loader.store.takePending(for: resolved)
                for callback in callbacks {
                    callback.onLoad?(image)
                }
                loadManager.itemEnd(resolved)
            } catch {
                loader.store.removeTask(for: resolved)
                let callbacks = loader.store.takePending(for: resolved)
                for callback in callbacks {
                    callback.onError?(error)
                }
                loadManager.itemError(resolved)
                loadManager.itemEnd(resolved)
            }
        }
        store.setTask(task, for: resolved)
    }

    private func finishFailure(resolved: String, error: Error) {
        store.removeTask(for: resolved)
        let callbacks = store.takePending(for: resolved)
        for callback in callbacks {
            callback.onError?(error)
        }
        manager.itemError(resolved)
        manager.itemEnd(resolved)
    }

    @concurrent nonisolated static func decodeImageSourceAsync(
        data: Data,
        options: ImageBitmapOptions? = nil,
    ) async throws -> ImageSource {
        try decodeImageSource(data: data, options: options)
    }

    nonisolated static func decodeImageSource(data: Data, options: ImageBitmapOptions? = nil) throws -> ImageSource {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw LoaderError("ImageLoader: Unable to decode image data.")
        }

        var imageOptions: [CFString: Any] = [
            kCGImageSourceShouldCacheImmediately: true
        ]

        var image: CGImage?
        if let options,
            let maxPixelSize = options.thumbnailMaxPixelSize,
            maxPixelSize > 0
        {
            imageOptions[kCGImageSourceCreateThumbnailFromImageAlways] = true
            imageOptions[kCGImageSourceCreateThumbnailWithTransform] = true
            imageOptions[kCGImageSourceThumbnailMaxPixelSize] = maxPixelSize
            image = CGImageSourceCreateThumbnailAtIndex(source, 0, imageOptions as CFDictionary)
        } else {
            image = CGImageSourceCreateImageAtIndex(source, 0, imageOptions as CFDictionary)
        }

        guard var decoded = image else {
            throw LoaderError("ImageLoader: Unable to decode image data.")
        }
        let flip = options?.imageOrientation == .flipY
        let premultiply = options?.premultiplyAlpha == .premultiply
        if flip || premultiply, let processed = renderPixelBuffer(decoded, flip: flip, premultiply: premultiply) {
            decoded = processed
        }
        return .cgImage(decoded)
    }

    nonisolated private static func renderPixelBuffer(
        _ image: CGImage,
        flip: Bool,
        premultiply: Bool,
    ) -> CGImage? {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0,
            let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)
        else {
            return nil
        }
        let bytesPerRow = width * 4
        guard
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else {
            return nil
        }
        if flip {
            context.translateBy(x: 0, y: CGFloat(height))
            context.scaleBy(x: 1, y: -1)
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard !premultiply, let data = context.data else {
            return context.makeImage()
        }
        let pixels = data.bindMemory(to: UInt8.self, capacity: bytesPerRow * height)
        let count = bytesPerRow * height
        var index = 0
        while index < count {
            let alpha = Int(pixels[index + 3])
            if alpha > 0 && alpha < 255 {
                pixels[index] = UInt8(Swift.min(255, (Int(pixels[index]) * 255 + alpha / 2) / alpha))
                pixels[index + 1] = UInt8(Swift.min(255, (Int(pixels[index + 1]) * 255 + alpha / 2) / alpha))
                pixels[index + 2] = UInt8(Swift.min(255, (Int(pixels[index + 2]) * 255 + alpha / 2) / alpha))
            }
            index += 4
        }
        guard let provider = CGDataProvider(data: Data(bytes: pixels, count: count) as CFData) else {
            return nil
        }
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent,
        )
    }
}
