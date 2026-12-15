/// Abstract base class for controls.
///
/// ```js
/// class MyControls extends THREE.Controls {
///   update( delta ) {}
/// }
/// ```
///
/// ```swift
/// final class MyControls: Controls {
///     override func update(_ delta: Float = 0) {}
/// }
/// ```
@MainActor
open class Controls: EventDispatcher {
    /// The mouse-button action assignments.
    ///
    /// ```js
    /// controls.mouseButtons.LEFT = MOUSE.ROTATE;
    /// ```
    ///
    /// ```swift
    /// controls.mouseButtons.LEFT = 0
    /// ```
    public struct MouseButtons: Sendable, Equatable {
        public var LEFT: Int?
        public var MIDDLE: Int?
        public var RIGHT: Int?

        public init(LEFT: Int? = nil, MIDDLE: Int? = nil, RIGHT: Int? = nil) {
            self.LEFT = LEFT
            self.MIDDLE = MIDDLE
            self.RIGHT = RIGHT
        }
    }

    /// The touch action assignments.
    ///
    /// ```js
    /// controls.touches.ONE = TOUCH.ROTATE;
    /// ```
    ///
    /// ```swift
    /// controls.touches.ONE = 0
    /// ```
    public struct TouchButtons: Sendable, Equatable {
        public var ONE: Int?
        public var TWO: Int?

        public init(ONE: Int? = nil, TWO: Int? = nil) {
            self.ONE = ONE
            self.TWO = TWO
        }
    }

    /// The object managed by the controls.
    public var object: Object3D

    /// The platform element used for event listeners.
    public var domElement: AnyObject?

    /// Whether the controls respond to user input.
    public var enabled: Bool = true

    /// The internal state of the controls.
    public var state: Int = -1

    /// Keyboard input definitions.
    public var keys: [String: Any] = [:]

    /// Mouse button action assignments.
    public var mouseButtons: MouseButtons = MouseButtons()

    /// Touch action assignments.
    public var touches: TouchButtons = TouchButtons()

    public init(_ object: Object3D, _ domElement: AnyObject? = nil) {
        self.object = object
        self.domElement = domElement
        super.init()
    }

    /// Connects the controls to the given element.
    open func connect(_ element: AnyObject) {
        if domElement != nil {
            disconnect()
        }
        domElement = element
    }

    /// Disconnects the controls from their element.
    open func disconnect() {}

    /// Frees internal resources and removes event listeners.
    open func dispose() {}

    /// Updates the controls for a simulation step.
    open func update(_ delta: Float = 0) {}
}
