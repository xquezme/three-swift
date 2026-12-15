import Foundation
import Synchronization

/// A native Swift task pool that limits concurrent asynchronous work.
///
/// ```js
/// const pool = new WorkerPool( 4 );
/// await pool.postMessage( payload );
/// ```
///
/// ```swift
/// let pool = WorkerPool(pool: 4)
/// let result = try await pool.postMessage(payload)
/// ```
public final class WorkerPool: Sendable {
    private struct Waiter: Sendable {
        let id: Int
        let continuation: CheckedContinuation<Void, Error>
    }

    private final class CancellationFlag: Sendable {
        private let lock = Mutex(false)

        func cancel() {
            lock.withLock { $0 = true }
        }

        var isCancelled: Bool {
            lock.withLock { $0 }
        }
    }

    private struct State: Sendable {
        var pool: Int
        var queue = 0
        var active = 0
        var nextWaiterID = 0
        var waiting: [Waiter] = []
        var creator: (@Sendable (Data) async throws -> Data)?
    }

    private let state: Mutex<State>

    /// The maximum number of concurrent tasks. Defaults to `4`.
    public var pool: Int {
        get { state.withLock { $0.pool } }
        set { setWorkerLimit(newValue) }
    }

    /// The number of queued jobs waiting for a free slot.
    public var queue: Int {
        state.withLock { $0.queue }
    }

    /// Creates a worker pool with the given worker limit.
    public init(pool: Int = 4) {
        state = Mutex(State(pool: Swift.max(1, pool)))
    }

    /// Sets the asynchronous worker function that processes each message.
    public func setWorkerCreator(_ creator: @escaping @Sendable (Data) async throws -> Data) {
        state.withLock { $0.creator = creator }
    }

    /// Sets the maximum number of concurrent workers.
    public func setWorkerLimit(_ pool: Int) {
        var waiting: [CheckedContinuation<Void, Error>] = []
        state.withLock { state in
            state.pool = Swift.max(1, pool)
            while state.active < state.pool, !state.waiting.isEmpty {
                state.active += 1
                state.queue = Swift.max(0, state.queue - 1)
                waiting.append(state.waiting.removeFirst().continuation)
            }
        }
        for continuation in waiting {
            continuation.resume()
        }
    }

    /// Sends a message to an idle worker and returns its result.
    public func postMessage(_ msg: Data) async throws -> Data {
        try Task.checkCancellation()
        try await acquireSlot()
        defer { releaseSlot() }
        try Task.checkCancellation()
        let creator = state.withLock { $0.creator }
        guard let creator else {
            throw Self.missingCreatorError()
        }
        return try await creator(msg)
    }

    /// Cancels pending work and clears queued jobs.
    public func dispose() {
        let waiting = state.withLock { state -> [CheckedContinuation<Void, Error>] in
            state.creator = nil
            state.queue = 0
            let waiting = state.waiting.map(\.continuation)
            state.waiting.removeAll()
            return waiting
        }
        for continuation in waiting {
            continuation.resume(throwing: Self.missingCreatorError())
        }
    }

    private func acquireSlot() async throws {
        try Task.checkCancellation()
        let waiterID = try state.withLock { state -> Int? in
            guard state.creator != nil else {
                throw Self.missingCreatorError()
            }
            if state.active < state.pool {
                state.active += 1
                return nil
            }
            state.queue += 1
            state.nextWaiterID += 1
            return state.nextWaiterID
        }
        guard let waiterID else {
            if Task.isCancelled {
                releaseSlot()
                throw CancellationError()
            }
            return
        }

        let cancellation = CancellationFlag()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                nonisolated(unsafe) var outcome: Result<Void, Error>?
                state.withLock { state in
                    if state.creator == nil {
                        state.queue = Swift.max(0, state.queue - 1)
                        outcome = .failure(Self.missingCreatorError())
                    } else if state.active < state.pool {
                        state.active += 1
                        state.queue = Swift.max(0, state.queue - 1)
                        outcome = .success(())
                    } else if cancellation.isCancelled {
                        state.queue = Swift.max(0, state.queue - 1)
                        outcome = .failure(CancellationError())
                    } else {
                        state.waiting.append(Waiter(id: waiterID, continuation: continuation))
                    }
                }
                if let outcome {
                    continuation.resume(with: outcome)
                }
            }
        } onCancel: {
            cancellation.cancel()
            nonisolated(unsafe) var continuation: CheckedContinuation<Void, Error>?
            state.withLock { state in
                if let index = state.waiting.firstIndex(where: { $0.id == waiterID }) {
                    state.queue = Swift.max(0, state.queue - 1)
                    continuation = state.waiting.remove(at: index).continuation
                }
            }
            continuation?.resume(throwing: CancellationError())
        }
    }

    private func releaseSlot() {
        nonisolated(unsafe) var continuation: CheckedContinuation<Void, Error>?
        state.withLock { state in
            guard !state.waiting.isEmpty else {
                state.active = Swift.max(0, state.active - 1)
                return
            }
            state.queue = Swift.max(0, state.queue - 1)
            continuation = state.waiting.removeFirst().continuation
        }
        continuation?.resume()
    }

    private static func missingCreatorError() -> NSError {
        NSError(
            domain: "WorkerPool",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "WorkerPool: No worker creator is set."],
        )
    }
}
