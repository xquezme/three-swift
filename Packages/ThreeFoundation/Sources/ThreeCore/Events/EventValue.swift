import Foundation

/// A typed payload value attached to an event.
///
/// ```js
/// const event = new THREE.Event( 'start' );
/// event.message = 'ready';
/// ```
///
/// ```swift
/// let event = Event("start", details: ["message": "ready"])
/// let message = event.value("message", as: String.self)
/// ```
public enum EventValue: Equatable, ExpressibleByStringLiteral, ExpressibleByIntegerLiteral,
    ExpressibleByFloatLiteral, ExpressibleByBooleanLiteral
{
    case string(String)
    case int(Int)
    case double(Double)
    case float(Float)
    case bool(Bool)
    case object(AnyObject)
    case payload(any EventPayload)
    case array([EventValue])
    case dictionary([String: EventValue])

    public init(stringLiteral value: String) {
        self = .string(value)
    }

    public init(integerLiteral value: Int) {
        self = .int(value)
    }

    public init(floatLiteral value: Double) {
        self = .double(value)
    }

    public init(booleanLiteral value: Bool) {
        self = .bool(value)
    }

    public init(_ value: String) {
        self = .string(value)
    }

    public init(_ value: Int) {
        self = .int(value)
    }

    public init(_ value: Double) {
        self = .double(value)
    }

    public init(_ value: Float) {
        self = .float(value)
    }

    public init(_ value: Bool) {
        self = .bool(value)
    }

    public init(_ value: AnyObject) {
        self = .object(value)
    }

    public init<Payload: EventPayload>(_ payload: Payload) {
        self = .payload(payload)
    }

    public static func == (lhs: EventValue, rhs: EventValue) -> Bool {
        switch (lhs, rhs) {
        case (.string(let a), .string(let b)): a == b
        case (.int(let a), .int(let b)): a == b
        case (.double(let a), .double(let b)): a == b
        case (.float(let a), .float(let b)): a == b
        case (.bool(let a), .bool(let b)): a == b
        case (.object(let a), .object(let b)): a === b
        case (.payload, .payload): false
        case (.array(let a), .array(let b)): a == b
        case (.dictionary(let a), .dictionary(let b)): a == b
        default: false
        }
    }
}
