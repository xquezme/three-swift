import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros

/// The expected response type of a `FileLoader` request.
@ThreeCaseNames
public enum FileLoaderResponseType: String, Sendable, CaseIterable {
    /// Decode text using the MIME type and default text encoding.
    case automatic = ""
    /// Decode text using the MIME type and default text encoding.
    case text
    /// Return raw bytes as a `Data` value.
    case arrayBuffer = "arraybuffer"
    /// Parse JSON into Foundation objects.
    case json
    /// Return raw bytes as a `Data` value.
    case blob
}

/// Loads arbitrary resources from local files or HTTP(S) endpoints.
///
/// `FileLoader` replaces the browser Fetch API with `URLSession` and Foundation
/// file reads. It supports text, array buffer, JSON, and blob response types.
///
/// ```js
/// const loader = new THREE.FileLoader();
/// const data = await loader.loadAsync( 'example.txt' );
/// ```
///
/// ```swift
/// let loader = FileLoader()
/// let data: String = try await loader.loadAsync("example.txt")
/// ```
open class FileLoader: Loader {
    /// The expected MIME type used to select a text encoding.
    public var mimeType: String = ""

    /// The expected response type.
    public var responseType: FileLoaderResponseType = .automatic

    private struct PendingRequest {
        let onLoad: ((Any) -> Void)?
        let onProgress: ((Loader.Progress) -> Void)?
        let onError: ((Error) -> Void)?
    }

    private let store = LoaderRequestStore<String, PendingRequest>()

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading the given URL and passes the decoded response to `onLoad`.
    ///
    /// ```js
    /// loader.load( 'example.txt', ( text ) => console.log( text ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("example.txt") { text in
    ///     print(text)
    /// }
    /// ```
    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        let cacheKey = "file:\(resolved)"

        if let cached = Cache.get(cacheKey, as: Any.self) {
            manager.itemStart(resolved)
            let loadManager = manager
            nonisolated(unsafe) let loadHandler = onLoad
            Task { @MainActor in
                loadHandler?(cached)
                loadManager.itemEnd(resolved)
            }
            return
        }

        let request = PendingRequest(onLoad: onLoad, onProgress: onProgress, onError: onError)
        guard store.enqueue(request, for: resolved) else { return }
        manager.itemStart(resolved)

        guard let resourceURL = LoaderNetworking.url(from: resolved) else {
            let callbacks = store.takePending(for: resolved)
            for callback in callbacks {
                callback.onError?(LoaderError("FileLoader: Invalid URL \"\(resolved)\"."))
            }
            manager.itemError(resolved)
            manager.itemEnd(resolved)
            return
        }

        let responseType = self.responseType
        let mimeType = self.mimeType
        let headers = self.requestHeader
        let withCredentials = self.withCredentials
        let cacheMode = self.cache
        let priority = self.priority
        nonisolated(unsafe) let loader = self
        let loadManager = self.manager

        let task = Task { @MainActor in
            do {
                let fetched = try await LoaderNetworking.fetchData(
                    resourceURL,
                    requestHeader: headers,
                    withCredentials: withCredentials,
                    cache: cacheMode,
                    priority: priority,
                )
                let value = try FileLoader.decode(
                    fetched.data,
                    responseType: responseType,
                    mimeType: mimeType,
                )
                Cache.add(cacheKey, value)
                loader.store.removeTask(for: resolved)
                let callbacks = loader.store.takePending(for: resolved)
                let total = fetched.expectedLength ?? 0
                let progress = Loader.Progress(
                    loaded: Double(fetched.data.count),
                    total: Double(total),
                    lengthComputable: total != 0,
                )
                for callback in callbacks {
                    callback.onProgress?(progress)
                    callback.onLoad?(value)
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

    /// Loads the given URL asynchronously and returns the decoded response.
    ///
    /// ```js
    /// const text = await loader.loadAsync( 'example.txt', onProgress );
    /// ```
    ///
    /// ```swift
    /// let text: String = try await loader.loadAsync("example.txt")
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Any?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            load(
                url,
                { value in
                    result = value
                    continuation.resume()
                },
                onProgress,
                { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("FileLoader: No result was produced for \"\(url)\".")
        }
        return result
    }

    /// Sets the expected response type.
    ///
    /// ```js
    /// loader.setResponseType( 'arraybuffer' );
    /// ```
    ///
    /// ```swift
    /// loader.setResponseType(.arrayBuffer)
    /// ```
    @discardableResult
    public func setResponseType(_ value: FileLoaderResponseType) -> Self {
        responseType = value
        return self
    }

    /// Sets the expected MIME type of the loaded file.
    ///
    /// ```js
    /// loader.setMimeType( 'text/plain; charset=utf-8' );
    /// ```
    ///
    /// ```swift
    /// loader.setMimeType("text/plain; charset=utf-8")
    /// ```
    @discardableResult
    public func setMimeType(_ value: String) -> Self {
        mimeType = value
        return self
    }

    /// Aborts ongoing requests.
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

    nonisolated static func decode(
        _ data: Data,
        responseType: FileLoaderResponseType,
        mimeType: String,
    ) throws -> Any {
        switch responseType {
        case .arrayBuffer, .blob:
            return data
        case .json:
            do {
                return try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            } catch {
                throw LoaderError("FileLoader: Unable to parse JSON response: \(error.localizedDescription)")
            }
        case .automatic, .text:
            return LoaderUtils.decodeText(data, mimeType)
        }
    }
}
