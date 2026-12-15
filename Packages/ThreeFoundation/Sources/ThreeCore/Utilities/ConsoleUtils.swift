import Foundation
import Synchronization

/// The method used for a console message.
public enum ConsoleMethod: String, Sendable, CaseIterable {
    case log
    case warn
    case error
}

/// A formatted console message.
public struct ConsoleMessage: Sendable, Equatable {
    /// The method that produced the message.
    public let method: ConsoleMethod
    /// The formatted message text.
    public let message: String

    public init(method: ConsoleMethod, message: String) {
        self.method = method
        self.message = message
    }
}

/// A destination for console messages.
public protocol ConsoleSink: Sendable {
    /// Writes one formatted console message.
    func write(_ message: ConsoleMessage)
}

/// A console sink that forwards messages to a closure.
public struct ConsoleHandlerSink: ConsoleSink, Sendable {
    /// The handler called with a method name and formatted message.
    public let handler: @Sendable (_ method: String, _ message: String) -> Void

    public init(handler: @escaping @Sendable (_ method: String, _ message: String) -> Void) {
        self.handler = handler
    }

    public func write(_ message: ConsoleMessage) {
        handler(message.method.rawValue, message.message)
    }
}

/// A console sink that writes to standard output and standard error.
public struct DefaultConsoleSink: ConsoleSink, Sendable {
    public init() {}

    public func write(_ message: ConsoleMessage) {
        let text = message.message + "\n"
        switch message.method {
        case .error:
            FileHandle.standardError.write(Data(text.utf8))
        case .log, .warn:
            print(message.message)
        }
    }
}

private struct ConsoleState: Sendable {
    var sink: (any ConsoleSink)?
    var warnedOnce: Set<String> = []
}

/// Routes messages to a configurable console sink.
///
/// ```js
/// THREE.setConsoleFunction( ( method, message, ...params ) => { ... } );
/// ```
///
/// ```swift
/// ConsoleOutput.setSink(ConsoleHandlerSink { method, message in
///     print("[\(method)] \(message)")
/// })
/// ```
public enum ConsoleOutput: Sendable {
    private static let state = Mutex(ConsoleState())

    /// Installs a console sink used by ``log(_:)``, ``warn(_:)``, ``error(_:)``, and
    /// ``warnOnce(_:)``.
    public static func setSink(_ sink: (any ConsoleSink)?) {
        state.withLock { $0.sink = sink }
    }

    /// Returns the installed console sink, or `nil` when the default sink is active.
    public static func currentSink() -> (any ConsoleSink)? {
        state.withLock { $0.sink }
    }

    private static func emit(_ method: ConsoleMethod, _ parts: [String]) {
        let message = ConsoleMessage(method: method, message: parts.joined(separator: " "))
        let sink = state.withLock { $0.sink }
        (sink ?? DefaultConsoleSink()).write(message)
    }

    /// Writes a log message through the configured console sink.
    public static func log(_ parts: String...) {
        emit(.log, parts)
    }

    /// Writes a warning through the configured console sink.
    public static func warn(_ parts: String...) {
        emit(.warn, parts)
    }

    /// Writes an error through the configured console sink.
    public static func error(_ parts: String...) {
        emit(.error, parts)
    }

    /// Writes a warning once per unique message.
    public static func warnOnce(_ parts: String...) {
        let text = parts.joined(separator: " ")
        let inserted = state.withLock { $0.warnedOnce.insert(text).inserted }
        if inserted {
            emit(.warn, [text])
        }
    }
}
