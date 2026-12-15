import Synchronization

/// Thread-safe storage for in-flight loader requests and their tasks.
final class LoaderRequestStore<Key: Hashable & Sendable, Request>: Sendable {
    private let lock = Mutex(())
    nonisolated(unsafe) private var pending: [Key: [Request]] = [:]
    nonisolated(unsafe) private var tasks: [Key: Task<Void, Never>] = [:]

    /// Adds a request. Returns `true` when the request starts a new load.
    @discardableResult
    func enqueue(_ request: Request, for key: Key) -> Bool {
        nonisolated(unsafe) var shouldStart = false
        lock.withLock { _ in
            if pending[key] != nil {
                pending[key]?.append(request)
            } else {
                pending[key] = [request]
                shouldStart = true
            }
        }
        return shouldStart
    }

    /// Removes and returns all requests waiting for a key.
    func takePending(for key: Key) -> [Request] {
        nonisolated(unsafe) var result: [Request] = []
        lock.withLock { _ in
            result = pending.removeValue(forKey: key) ?? []
        }
        return result
    }

    /// Stores the task for a key.
    func setTask(_ task: Task<Void, Never>, for key: Key) {
        lock.withLock { _ in
            tasks[key] = task
        }
    }

    /// Removes the task for a key.
    func removeTask(for key: Key) {
        lock.withLock { _ in
            _ = tasks.removeValue(forKey: key)
        }
    }

    /// Cancels every tracked task.
    func cancelAllTasks() {
        nonisolated(unsafe) var current: [Task<Void, Never>] = []
        lock.withLock { _ in
            current = Array(tasks.values)
        }
        for task in current {
            task.cancel()
        }
    }
}
