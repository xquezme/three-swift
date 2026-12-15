/// A value type that can be carried in an `EventValue`.
public protocol EventPayload {
    /// Returns the event payload representation of this value.
    var eventValue: EventValue { get }
}
