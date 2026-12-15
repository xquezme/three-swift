import Foundation
import Synchronization

/// A global caching system used by loaders.
///
/// ```js
/// THREE.Cache.enabled = true;
/// THREE.Cache.add( 'key', file );
/// const file = THREE.Cache.get( 'key' );
/// ```
///
/// ```swift
/// Cache.enabled = true
/// Cache.add("key", data)
/// let cached: Data? = Cache.get("key", as: Data.self)
/// ```
public enum Cache: Sendable {
    private static let lock = Mutex(())
    nonisolated(unsafe) private static var enabledStorage = false
    nonisolated(unsafe) private static var storage: [String: Any] = [:]

    /// Whether caching is enabled.
    public static var enabled: Bool {
        get {
            lock.withLock { _ in enabledStorage }
        }
        set {
            lock.withLock { _ in enabledStorage = newValue }
        }
    }

    /// The number of cached entries.
    public static var count: Int {
        lock.withLock { _ in storage.count }
    }

    /// The cached keys.
    public static var keys: [String] {
        lock.withLock { _ in Array(storage.keys) }
    }

    /// The dictionary holding cached files.
    public static var files: [String: Any] {
        get {
            nonisolated(unsafe) var result: [String: Any] = [:]
            lock.withLock { _ in result = storage }
            return result
        }
        set {
            lock.withLock { _ in storage = newValue }
        }
    }

    private static func isBlobURL(_ key: String) -> Bool {
        guard let colon = key.firstIndex(of: ":") else { return false }
        let urlString = String(key[key.index(after: colon)...])
        guard let url = URL(string: urlString), let scheme = url.scheme else { return false }
        return scheme.lowercased() == "blob"
    }

    /// Adds a cache entry. Ignored when caching is disabled.
    public static func add<Value>(_ key: String, _ file: Value) {
        guard !isBlobURL(key) else { return }
        lock.withLock { _ in
            guard enabledStorage else { return }
            storage[key] = file
        }
    }

    /// Returns the cached value for the given key, or `nil`.
    public static func get<Value>(_ key: String, as type: Value.Type = Value.self) -> Value? {
        guard !isBlobURL(key) else { return nil }
        nonisolated(unsafe) var result: Value?
        lock.withLock { _ in
            guard enabledStorage else { return }
            guard let stored = storage[key] else { return }
            result = stored as? Value
        }
        return result
    }

    /// Removes the cached value associated with the given key.
    public static func remove(_ key: String) {
        lock.withLock { _ in
            _ = storage.removeValue(forKey: key)
        }
    }

    /// Removes all cached values.
    public static func clear() {
        lock.withLock { _ in
            storage = [:]
        }
    }
}
