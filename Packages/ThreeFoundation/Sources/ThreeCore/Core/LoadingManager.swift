import Foundation
import Synchronization

/// A cancellation signal for loader requests.
///
/// ```js
/// const signal = controller.signal;
/// console.log( signal.aborted );
/// ```
///
/// ```swift
/// let signal = controller.signal
/// print(signal.aborted)
/// ```
public final class AbortSignal: Sendable {
    private let lock = Mutex(false)

    /// Whether the signal has been aborted.
    public var aborted: Bool {
        lock.withLock { $0 }
    }

    /// Alias for `aborted`.
    public var isAborted: Bool { aborted }

    init() {}

    func abort() {
        lock.withLock { $0 = true }
    }
}

/// A controller that can abort loader requests.
///
/// ```js
/// const controller = new AbortController();
/// controller.abort();
/// ```
///
/// ```swift
/// let controller = AbortController()
/// controller.abort()
/// ```
public final class AbortController: Sendable {
    /// The cancellation signal of this controller.
    public let signal = AbortSignal()

    public init() {}

    /// Aborts requests associated with the controller's signal.
    public func abort() {
        signal.abort()
    }
}

/// Tracks loaded and pending resources for loaders.
///
/// ```js
/// const manager = new THREE.LoadingManager();
/// manager.onLoad = () => console.log( 'Loading complete!' );
/// ```
///
/// ```swift
/// let manager = LoadingManager()
/// manager.onLoad = { print("Loading complete!") }
/// ```
public final class LoadingManager: Sendable {
    /// The shared default loading manager.
    public static let `default` = LoadingManager()

    private let lock = Mutex(())
    nonisolated(unsafe) private var onStartStorage: ((String, Int, Int) -> Void)?
    nonisolated(unsafe) private var onLoadStorage: (() -> Void)?
    nonisolated(unsafe) private var onProgressStorage: ((String, Int, Int) -> Void)?
    nonisolated(unsafe) private var onErrorStorage: ((String) -> Void)?

    private struct Handler {
        let regex: NSRegularExpression
        let loader: Loader
    }

    /// Called when an item starts loading.
    public var onStart: ((String, Int, Int) -> Void)? {
        get { lock.withLock { _ in onStartStorage } }
        set { lock.withLock { _ in onStartStorage = newValue } }
    }

    /// Called when all items have loaded.
    public var onLoad: (() -> Void)? {
        get { lock.withLock { _ in onLoadStorage } }
        set { lock.withLock { _ in onLoadStorage = newValue } }
    }

    /// Called when a single item has loaded.
    public var onProgress: ((String, Int, Int) -> Void)? {
        get { lock.withLock { _ in onProgressStorage } }
        set { lock.withLock { _ in onProgressStorage = newValue } }
    }

    /// Called when an error occurs.
    public var onError: ((String) -> Void)? {
        get { lock.withLock { _ in onErrorStorage } }
        set { lock.withLock { _ in onErrorStorage = newValue } }
    }

    nonisolated(unsafe) private var isLoading = false
    nonisolated(unsafe) private var itemsLoaded = 0
    nonisolated(unsafe) private var itemsTotal = 0
    nonisolated(unsafe) private var urlModifier: ((String) -> String)?
    nonisolated(unsafe) private var handlers: [Handler] = []
    var _abortController: AbortController? {
        get { lock.withLock { _ in abortControllerStorage } }
        set { lock.withLock { _ in abortControllerStorage = newValue } }
    }
    nonisolated(unsafe) private var abortControllerStorage: AbortController?

    public init(
        _ onLoad: (() -> Void)? = nil,
        _ onProgress: ((String, Int, Int) -> Void)? = nil,
        _ onError: ((String) -> Void)? = nil,
    ) {
        self.onLoad = onLoad
        self.onProgress = onProgress
        self.onError = onError
    }

    /// Called by a loader when an item starts loading.
    public func itemStart(_ url: String) {
        nonisolated(unsafe) var callback: ((String, Int, Int) -> Void)?
        nonisolated(unsafe) var loaded = 0
        nonisolated(unsafe) var total = 0
        nonisolated(unsafe) var notify = false
        lock.withLock { _ in
            itemsTotal += 1
            loaded = itemsLoaded
            total = itemsTotal
            if !isLoading {
                notify = true
                callback = onStartStorage
            }
            isLoading = true
        }
        if notify {
            callback?(url, loaded, total)
        }
    }

    /// Called by a loader when an item finishes loading.
    public func itemEnd(_ url: String) {
        nonisolated(unsafe) var progress: ((String, Int, Int) -> Void)?
        nonisolated(unsafe) var completion: (() -> Void)?
        nonisolated(unsafe) var loaded = 0
        nonisolated(unsafe) var total = 0
        nonisolated(unsafe) var shouldComplete = false
        lock.withLock { _ in
            itemsLoaded += 1
            loaded = itemsLoaded
            total = itemsTotal
            progress = onProgressStorage
            if itemsLoaded == itemsTotal {
                isLoading = false
                shouldComplete = true
                completion = onLoadStorage
            }
        }
        progress?(url, loaded, total)
        if shouldComplete {
            completion?()
        }
    }

    /// Called by a loader when an item fails to load.
    public func itemError(_ url: String) {
        let callback = lock.withLock { _ in onErrorStorage }
        callback?(url)
    }

    /// Resolves a URL through the configured URL modifier.
    public func resolveURL(_ url: String) -> String {
        let normalized = url.precomposedStringWithCanonicalMapping
        let transform = lock.withLock { _ in urlModifier }
        if let transform {
            return transform(normalized)
        }
        return normalized
    }

    /// Sets a callback that transforms resource URLs before requests.
    @discardableResult
    public func setURLModifier(_ transform: @escaping (String) -> String) -> Self {
        lock.withLock { _ in urlModifier = transform }
        return self
    }

    /// Registers a loader for file names matching the given regular expression.
    @discardableResult
    public func addHandler(_ regex: NSRegularExpression, _ loader: Loader) -> Self {
        lock.withLock { _ in handlers.append(Handler(regex: regex, loader: loader)) }
        return self
    }

    /// Removes the handler registered for the given regular expression.
    @discardableResult
    public func removeHandler(_ regex: NSRegularExpression) -> Self {
        lock.withLock { _ in
            if let index = handlers.firstIndex(where: { $0.regex === regex }) {
                handlers.remove(at: index)
            }
        }
        return self
    }

    /// Returns the registered loader for the given file name, or `nil`.
    public func getHandler(_ file: String) -> Loader? {
        let current = lock.withLock { _ in handlers }
        let range = NSRange(location: 0, length: (file as NSString).length)
        for handler in current where handler.regex.firstMatch(in: file, options: [], range: range) != nil {
            return handler.loader
        }
        return nil
    }

    /// Lazily creates the abort controller used by loaders sharing this manager.
    public var abortController: AbortController {
        lock.withLock { _ in
            if let abortControllerStorage {
                return abortControllerStorage
            }
            let controller = AbortController()
            abortControllerStorage = controller
            return controller
        }
    }

    /// Aborts ongoing requests and resets the abort controller.
    @discardableResult
    public func abort() -> Self {
        nonisolated(unsafe) var controller: AbortController?
        lock.withLock { _ in
            controller = abortControllerStorage
            abortControllerStorage = nil
        }
        controller?.abort()
        return self
    }
}
