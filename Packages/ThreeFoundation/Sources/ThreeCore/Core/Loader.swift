import Foundation
import ThreeMacros

/// Abstract base class for asset loaders.
///
/// ```js
/// const loader = new THREE.Loader();
/// loader.setPath( 'assets/' ).setCrossOrigin( 'anonymous' );
/// ```
///
/// ```swift
/// let loader = Loader()
/// loader.setPath("assets/").setCrossOrigin("anonymous")
/// ```
open class Loader {
    /// The default material name used by loaders.
    public static let DEFAULT_MATERIAL_NAME = "__DEFAULT"

    /// A progress payload reported while loading.
    ///
    /// ```js
    /// loader.load( 'model.glb', onLoad, ( event ) => console.log( event.loaded, event.total ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.glb", onLoad, { progress in print(progress.loaded, progress.total) })
    /// ```
    @ThreeMemberwiseInit
    public struct Progress: Sendable {
        @ThreeInit(default: 0)
        public var loaded: Double
        @ThreeInit(default: 0)
        public var total: Double
        @ThreeInit(default: false)
        public var lengthComputable: Bool
    }

    /// The loading manager used by this loader.
    public var manager: LoadingManager

    /// The cross-origin setting for requests.
    public var crossOrigin: LoaderCrossOrigin = .anonymous

    /// Whether requests include credentials.
    public var withCredentials: Bool = false

    /// The base path from which the asset is loaded.
    public var path: String = ""

    /// The base path for dependent resources such as textures.
    public var resourcePath: String = ""

    /// Request headers sent with HTTP requests.
    public var requestHeader: [String: String] = [:]

    /// A request priority hint.
    public var priority: RequestPriority = .auto

    /// The HTTP cache mode for fetch-style requests.
    public var cache: RequestCache = .default

    public init(_ manager: LoadingManager? = nil) {
        self.manager = manager ?? LoadingManager.default
    }

    /// Loads an asset from a URL. Concrete loaders override this method.
    open func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {}

    /// An asynchronous version of `load(_:_:_:_:)`.
    open func loadAsync(
        _ url: String,
        _ onProgress: ((Progress) -> Void)? = nil,
    ) async throws -> Any {
        throw LoaderNotImplementedError()
    }

    /// Loads an asset and returns it as the requested result type.
    ///
    /// ```js
    /// const geometry = await loader.loadAsync( 'model.ply' );
    /// ```
    ///
    /// ```swift
    /// let geometry: BufferGeometry = try await loader.loadAsync("model.ply")
    /// ```
    public func loadAsync<Result>(
        _ url: String,
        _ onProgress: ((Progress) -> Void)? = nil,
    ) async throws -> Result {
        let untyped: (String, ((Progress) -> Void)?) async throws -> Any = self.loadAsync
        let value = try await untyped(url, onProgress)
        guard let result = value as? Result else {
            throw LoaderResultTypeMismatchError(url: url, expected: String(describing: Result.self))
        }
        return result
    }

    /// Parses loaded data. Concrete loaders override this method.
    open func parse(_ data: Any) -> Any? {
        nil
    }

    /// Parses data and returns the requested result type.
    ///
    /// ```js
    /// const geometry = loader.parse( data );
    /// ```
    ///
    /// ```swift
    /// let geometry: BufferGeometry? = loader.parse(data, as: BufferGeometry.self)
    /// ```
    public func parse<Result>(_ data: Any, as resultType: Result.Type) -> Result? {
        let untyped: (Any) -> Any? = self.parse
        guard let value = untyped(data) else { return nil }
        return value as? Result
    }

    /// Sets the `crossOrigin` value.
    @discardableResult
    public func setCrossOrigin(_ crossOrigin: LoaderCrossOrigin) -> Self {
        self.crossOrigin = crossOrigin
        return self
    }

    /// Sets whether requests include credentials.
    @discardableResult
    public func setWithCredentials(_ value: Bool) -> Self {
        withCredentials = value
        return self
    }

    /// Sets the base path for assets.
    @discardableResult
    public func setPath(_ path: String) -> Self {
        self.path = path
        return self
    }

    /// Sets the base path for dependent resources.
    @discardableResult
    public func setResourcePath(_ resourcePath: String) -> Self {
        self.resourcePath = resourcePath
        return self
    }

    /// Sets request headers.
    @discardableResult
    public func setRequestHeader(_ requestHeader: [String: String]) -> Self {
        self.requestHeader = requestHeader
        return self
    }

    /// Sets the request priority hint.
    @discardableResult
    public func setPriority(_ value: RequestPriority) -> Self {
        priority = value
        return self
    }

    /// Sets the HTTP cache mode.
    @discardableResult
    public func setCache(_ value: RequestCache) -> Self {
        cache = value
        return self
    }

    /// Cancels ongoing requests in concrete loaders.
    @discardableResult
    open func abort() -> Self {
        self
    }
}

struct LoaderNotImplementedError: Error, Sendable {}

/// An error thrown when a loader returns a value that does not match the requested result type.
public struct LoaderResultTypeMismatchError: Error, LocalizedError, Sendable, Equatable {
    /// The URL passed to the loader.
    public let url: String
    /// The expected result type name.
    public let expected: String

    public init(url: String, expected: String) {
        self.url = url
        self.expected = expected
    }

    public var errorDescription: String? {
        "Loader: Loaded value for \"\(url)\" does not match \(expected)."
    }
}
