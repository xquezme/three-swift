import Foundation

/// A two-dimensional point in logical view coordinates or pixel coordinates.
public struct MetalPoint: Sendable, Equatable {
    /// The horizontal coordinate.
    public let x: Double
    /// The vertical coordinate.
    public let y: Double

    /// Creates a point.
    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// A pointer button identifier.
public enum MetalPointerButton: Sendable, Equatable, CaseIterable {
    /// The primary button or touch contact.
    case primary
    /// The secondary button.
    case secondary
    /// The middle button.
    case middle
    /// No button, used for hover and move events.
    case none
}

/// Keyboard and pointer modifier flags.
public struct MetalModifiers: OptionSet, Sendable, Equatable {
    /// The raw option bitmask.
    public let rawValue: Int

    /// Creates a modifier set from a raw value.
    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// Shift is held.
    public static let shift = MetalModifiers(rawValue: 1 << 0)
    /// Control is held.
    public static let control = MetalModifiers(rawValue: 1 << 1)
    /// Option or Alt is held.
    public static let option = MetalModifiers(rawValue: 1 << 2)
    /// Command or Meta is held.
    public static let command = MetalModifiers(rawValue: 1 << 3)
    /// Caps Lock is active.
    public static let capsLock = MetalModifiers(rawValue: 1 << 4)
    /// Function is held.
    public static let function = MetalModifiers(rawValue: 1 << 5)
}

/// A pointer or touch event delivered by a platform view.
public struct MetalPointerEvent: Sendable, Equatable {
    /// The pointer event phase.
    public enum Phase: Sendable, Equatable {
        /// A pointer or touch began.
        case began
        /// A pointer or touch moved.
        case moved
        /// A pointer or touch ended.
        case ended
        /// A pointer or touch was cancelled.
        case cancelled
        /// A pointer hovered without a button press.
        case hover
    }

    /// The event phase.
    public let phase: Phase
    /// The location in logical view coordinates.
    public let location: MetalPoint
    /// The location in drawable pixel coordinates.
    public let pixelLocation: MetalPoint
    /// The button associated with the event.
    public let button: MetalPointerButton
    /// The active modifier keys.
    public let modifiers: MetalModifiers
    /// The event timestamp in seconds.
    public let timestamp: TimeInterval
    /// The pointer or touch identifier.
    public let pointerId: Int
    /// The normalized pressure for touch or force-capable pointers.
    public let pressure: Double

    /// Creates a pointer event.
    public init(
        phase: Phase,
        location: MetalPoint,
        pixelLocation: MetalPoint,
        button: MetalPointerButton = .primary,
        modifiers: MetalModifiers = [],
        timestamp: TimeInterval = 0,
        pointerId: Int = 0,
        pressure: Double = 0
    ) {
        self.phase = phase
        self.location = location
        self.pixelLocation = pixelLocation
        self.button = button
        self.modifiers = modifiers
        self.timestamp = timestamp
        self.pointerId = pointerId
        self.pressure = pressure
    }
}

/// A keyboard event delivered by a platform view.
public struct MetalKeyEvent: Sendable, Equatable {
    /// The key event phase.
    public enum Phase: Sendable, Equatable {
        /// A key was pressed.
        case down
        /// A key was released.
        case up
    }

    /// The event phase.
    public let phase: Phase
    /// The platform key code or key identifier.
    public let keyCode: Int
    /// The characters produced by the key, if any.
    public let characters: String
    /// Whether this is an auto-repeat key event.
    public let isRepeat: Bool
    /// The active modifier keys.
    public let modifiers: MetalModifiers
    /// The event timestamp in seconds.
    public let timestamp: TimeInterval

    /// Creates a key event.
    public init(
        phase: Phase,
        keyCode: Int,
        characters: String = "",
        isRepeat: Bool = false,
        modifiers: MetalModifiers = [],
        timestamp: TimeInterval = 0
    ) {
        self.phase = phase
        self.keyCode = keyCode
        self.characters = characters
        self.isRepeat = isRepeat
        self.modifiers = modifiers
        self.timestamp = timestamp
    }
}

/// A scroll wheel or trackpad scroll event.
public struct MetalScrollEvent: Sendable, Equatable {
    /// The location in logical view coordinates.
    public let location: MetalPoint
    /// The location in drawable pixel coordinates.
    public let pixelLocation: MetalPoint
    /// The horizontal scroll delta.
    public let deltaX: Double
    /// The vertical scroll delta.
    public let deltaY: Double
    /// Whether the event originates from a precise trackpad.
    public let isPrecise: Bool
    /// The active modifier keys.
    public let modifiers: MetalModifiers
    /// The event timestamp in seconds.
    public let timestamp: TimeInterval

    /// Creates a scroll event.
    public init(
        location: MetalPoint,
        pixelLocation: MetalPoint,
        deltaX: Double,
        deltaY: Double,
        isPrecise: Bool = false,
        modifiers: MetalModifiers = [],
        timestamp: TimeInterval = 0
    ) {
        self.location = location
        self.pixelLocation = pixelLocation
        self.deltaX = deltaX
        self.deltaY = deltaY
        self.isPrecise = isPrecise
        self.modifiers = modifiers
        self.timestamp = timestamp
    }
}

/// The kind of continuous gesture recognized by a platform view.
public enum MetalGestureKind: Sendable, Equatable {
    /// A pinch or magnification gesture.
    case pinch
    /// A rotation gesture.
    case rotate
}

/// A continuous gesture event delivered by a platform view.
public struct MetalGestureEvent: Sendable, Equatable {
    /// The gesture kind.
    public let kind: MetalGestureKind
    /// The cumulative scale or rotation value.
    public let value: Double
    /// The gesture center in logical view coordinates.
    public let location: MetalPoint
    /// The gesture center in drawable pixel coordinates.
    public let pixelLocation: MetalPoint
    /// Whether the gesture is still active.
    public let isActive: Bool
    /// The event timestamp in seconds.
    public let timestamp: TimeInterval

    /// Creates a gesture event.
    public init(
        kind: MetalGestureKind,
        value: Double,
        location: MetalPoint,
        pixelLocation: MetalPoint,
        isActive: Bool,
        timestamp: TimeInterval = 0
    ) {
        self.kind = kind
        self.value = value
        self.location = location
        self.pixelLocation = pixelLocation
        self.isActive = isActive
        self.timestamp = timestamp
    }
}

/// An input event delivered by a platform Metal view.
public enum MetalViewEvent: Sendable, Equatable {
    /// A pointer or touch event.
    case pointer(MetalPointerEvent)
    /// A keyboard event.
    case key(MetalKeyEvent)
    /// A scroll event.
    case scroll(MetalScrollEvent)
    /// A pinch or rotation gesture.
    case gesture(MetalGestureEvent)
}
