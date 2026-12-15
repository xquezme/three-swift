import CoreGraphics
import Foundation
import ImageIO
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
import ThreeTextures

/// Options configuring how an image bitmap is decoded.
///
/// This mirrors the `options` object accepted by the browser `createImageBitmap`
/// API. Native decoding applies `resizeWidth`/`resizeHeight` through ImageIO
/// thumbnails, `imageOrientation` by flipping the decoded image, and
/// `premultiplyAlpha` by scaling the color channels by alpha.
///
/// ```js
/// const loader = new THREE.ImageBitmapLoader();
/// loader.setOptions( { premultiplyAlpha: 'premultiply', resizeWidth: 128 } );
/// ```
///
/// ```swift
/// let loader = ImageBitmapLoader()
/// loader.setOptions(ImageBitmapOptions(premultiplyAlpha: .premultiply, resizeWidth: 128))
/// ```
@ThreeMemberwiseInit
public struct ImageBitmapOptions: Sendable, Equatable {
    /// The image orientation.
    @ThreeInit(default: nil)
    public var imageOrientation: ImageOrientation?

    /// The alpha premultiplication mode.
    @ThreeInit(default: ImagePremultiplyAlpha.none)
    public var premultiplyAlpha: ImagePremultiplyAlpha

    /// The target decode width.
    @ThreeInit(default: nil)
    public var resizeWidth: Int?

    /// The target decode height.
    @ThreeInit(default: nil)
    public var resizeHeight: Int?

    var thumbnailMaxPixelSize: Int? {
        let width = resizeWidth ?? 0
        let height = resizeHeight ?? 0
        let maximum = Swift.max(width, height)
        return maximum > 0 ? maximum : nil
    }
}

/// Loads images asynchronously into `ImageSource` values.
///
/// The browser `createImageBitmap()` pathway is replaced with `ImageIO` and
/// `CoreGraphics`. The result is an `ImageSource` wrapping a `CGImage`.
///
/// ```js
/// const loader = new THREE.ImageBitmapLoader();
/// loader.setOptions( { imageOrientation: 'flipY' } );
/// const imageBitmap = await loader.loadAsync( 'image.png' );
/// const texture = new THREE.Texture( imageBitmap );
/// ```
///
/// ```swift
/// let loader = ImageBitmapLoader()
/// loader.setOptions(ImageBitmapOptions(imageOrientation: .flipY))
/// let imageBitmap: ImageSource = try await loader.loadAsync("image.png")
/// let texture = Texture(imageBitmap)
/// ```
@ThreeFlag("isImageBitmapLoader")
open class ImageBitmapLoader: Loader {
    /// Options applied while decoding the image.
    public var options: ImageBitmapOptions = ImageBitmapOptions()

    private struct PendingRequest {
        let onLoad: ((ImageSource) -> Void)?
        let onError: ((Error) -> Void)?
        let manager: LoadingManager
        let url: String
    }

    private static let sharedPending = LoaderRequestStore<String, PendingRequest>()
    private let store = LoaderRequestStore<String, PendingRequest>()

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the image decoding options.
    ///
    /// ```js
    /// loader.setOptions( { premultiplyAlpha: 'premultiply' } );
    /// ```
    ///
    /// ```swift
    /// loader.setOptions(ImageBitmapOptions(premultiplyAlpha: .premultiply))
    /// ```
    @discardableResult
    public func setOptions(_ options: ImageBitmapOptions) -> Self {
        self.options = options
        return self
    }

    /// Starts loading the image bitmap at the given URL.
    ///
    /// ```js
    /// loader.load( 'image.png', ( imageBitmap ) => console.log( imageBitmap ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { imageBitmap in
    ///     print(imageBitmap.size.width)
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

    /// Starts loading the image bitmap at the given URL and delivers an `ImageSource`.
    ///
    /// ```js
    /// loader.load( 'image.png', ( imageBitmap ) => console.log( imageBitmap ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { imageBitmap in
    ///     print(imageBitmap.size.width, imageBitmap.size.height)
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

    /// Loads the image bitmap at the given URL asynchronously.
    ///
    /// ```js
    /// const imageBitmap = await loader.loadAsync( 'image.png' );
    /// ```
    ///
    /// ```swift
    /// let imageBitmap: ImageSource = try await loader.loadAsync("image.png")
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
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
            throw LoaderError("ImageBitmapLoader: No image bitmap was decoded for \"\(url)\".")
        }
        return result
    }

    /// Aborts ongoing fetch requests.
    ///
    /// ```js
    /// loader.abort();
    /// ```
    ///
    /// ```swift
    /// loader.abort()
    /// ```
    @discardableResult
    open override func abort() -> Self {
        store.cancelAllTasks()
        return self
    }

    private func startLoad(
        _ url: String,
        onLoad: ((ImageSource) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        let cacheKey = "image-bitmap:\(resolved)"
        let cacheEnabled = Cache.enabled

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

        let request = PendingRequest(
            onLoad: onLoad,
            onError: onError,
            manager: manager,
            url: resolved,
        )

        if cacheEnabled {
            if !Self.sharedPending.enqueue(request, for: cacheKey) {
                manager.itemStart(resolved)
                return
            }
        }
        manager.itemStart(resolved)

        guard let resourceURL = LoaderNetworking.url(from: resolved) else {
            finishFailure(
                cacheKey: cacheKey,
                resolved: resolved,
                error: LoaderError("ImageBitmapLoader: Invalid URL \"\(resolved)\"."),
                cacheEnabled: cacheEnabled,
                onError: onError,
            )
            return
        }

        let headers = requestHeader
        let withCredentials = withCredentials
        let cacheMode = cache
        let priority = priority
        let options = self.options

        nonisolated(unsafe) let loader = self
        let loadManager = manager
        nonisolated(unsafe) let loadHandler = onLoad
        nonisolated(unsafe) let errorHandler = onError
        let task = Task { @MainActor in
            do {
                let fetched = try await LoaderNetworking.fetchData(
                    resourceURL,
                    requestHeader: headers,
                    withCredentials: withCredentials,
                    cache: cacheMode,
                    priority: priority,
                )
                let image = try await ImageLoader.decodeImageSourceAsync(data: fetched.data, options: options)
                Cache.add(cacheKey, image)
                loader.store.removeTask(for: resolved)
                if cacheEnabled {
                    let callbacks = ImageBitmapLoader.sharedPending.takePending(for: cacheKey)
                    for callback in callbacks {
                        callback.onLoad?(image)
                        callback.manager.itemEnd(callback.url)
                    }
                } else {
                    loadHandler?(image)
                    loadManager.itemEnd(resolved)
                }
            } catch {
                loader.store.removeTask(for: resolved)
                if cacheEnabled {
                    Cache.remove(cacheKey)
                    let callbacks = ImageBitmapLoader.sharedPending.takePending(for: cacheKey)
                    for callback in callbacks {
                        callback.onError?(error)
                        callback.manager.itemError(callback.url)
                        callback.manager.itemEnd(callback.url)
                    }
                } else {
                    errorHandler?(error)
                    loadManager.itemError(resolved)
                    loadManager.itemEnd(resolved)
                }
            }
        }
        store.setTask(task, for: resolved)
    }

    private func finishFailure(
        cacheKey: String,
        resolved: String,
        error: Error,
        cacheEnabled: Bool,
        onError: ((Error) -> Void)?,
    ) {
        store.removeTask(for: resolved)
        if cacheEnabled {
            let callbacks = ImageBitmapLoader.sharedPending.takePending(for: cacheKey)
            for callback in callbacks {
                callback.onError?(error)
                callback.manager.itemError(callback.url)
                callback.manager.itemEnd(callback.url)
            }
        } else {
            onError?(error)
            manager.itemError(resolved)
            manager.itemEnd(resolved)
        }
    }
}
