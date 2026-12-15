#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeControls
    import ThreeMaterials
    import ThreeGeometries
    import ThreeObjects
    import ThreeCore
    import ThreeMath

    @objc(TSWControlsHost)
    public final class TSWControlsHost: NSObject, ControlsHost {
        @objc public var width: Float
        @objc public var height: Float
        @objc public var cursor: String = "auto"
        @objc public var pointerLocked: Bool = false
        public var pendingPointerCaptures = Set<Int>()

        @objc public init(width: Float, height: Float) {
            self.width = width
            self.height = height
            super.init()
        }

        public var bounds: Rect2 {
            Rect2(left: 0, top: 0, width: Float(width), height: Float(height))
        }
        public func setCursor(_ cursor: String) { self.cursor = cursor }
        public func setPointerCapture(_ pointerId: Int) { pendingPointerCaptures.insert(pointerId) }
        public func releasePointerCapture(_ pointerId: Int) { pendingPointerCaptures.remove(pointerId) }
        public var isPointerLocked: Bool { pointerLocked }
        public func requestPointerLock(unadjustedMovement: Bool) { pointerLocked = true }
        public func exitPointerLock() { pointerLocked = false }
    }

    @objc(TSWOrbitCursorStyle)
    public final class TSWOrbitCursorStyle: NSObject {
        let value: OrbitCursorStyle
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = OrbitCursorStyle(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .auto
                valid = false
            }
            super.init()
        }

        init(value: OrbitCursorStyle) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWOrbitCursorStyle) -> Bool {
            value == other.value
        }

        @objc public static var auto: TSWOrbitCursorStyle { TSWOrbitCursorStyle(value: .auto) }
        @objc public static var grab: TSWOrbitCursorStyle { TSWOrbitCursorStyle(value: .grab) }
    }

    @objc(TSWOrbitControls)
    public class TSWOrbitControls: NSObject {
        let orbit: OrbitControls
        public init(controls: OrbitControls) {
            self.orbit = controls
            super.init()
        }
        @objc(initWithObject:host:)
        public convenience init(object: TSWObject3D, host: TSWControlsHost?) {
            self.init(controls: OrbitControls(object.object, host))
        }
        @objc public var target: TSWVector3 {
            get { TSWVector3(value: orbit.target) }
            set { orbit.target.copy(newValue.value) }
        }
        @objc public var minDistance: Float {
            get { orbit.minDistance }
            set { orbit.minDistance = newValue }
        }
        @objc public var maxDistance: Float {
            get { orbit.maxDistance }
            set { orbit.maxDistance = newValue }
        }
        @objc public var enableDamping: Bool {
            get { orbit.enableDamping }
            set { orbit.enableDamping = newValue }
        }
        @objc public var dampingFactor: Float {
            get { orbit.dampingFactor }
            set { orbit.dampingFactor = newValue }
        }
        @objc public var enableZoom: Bool {
            get { orbit.enableZoom }
            set { orbit.enableZoom = newValue }
        }
        @objc public var enableRotate: Bool {
            get { orbit.enableRotate }
            set { orbit.enableRotate = newValue }
        }
        @objc public var enablePan: Bool {
            get { orbit.enablePan }
            set { orbit.enablePan = newValue }
        }
        @objc public var autoRotate: Bool {
            get { orbit.autoRotate }
            set { orbit.autoRotate = newValue }
        }
        @objc public var autoRotateSpeed: Float {
            get { orbit.autoRotateSpeed }
            set { orbit.autoRotateSpeed = newValue }
        }
        @objc public var minPolarAngle: Float {
            get { orbit.minPolarAngle }
            set { orbit.minPolarAngle = newValue }
        }
        @objc public var maxPolarAngle: Float {
            get { orbit.maxPolarAngle }
            set { orbit.maxPolarAngle = newValue }
        }
        @objc public var minAzimuthAngle: Float {
            get { orbit.minAzimuthAngle }
            set { orbit.minAzimuthAngle = newValue }
        }
        @objc public var maxAzimuthAngle: Float {
            get { orbit.maxAzimuthAngle }
            set { orbit.maxAzimuthAngle = newValue }
        }
        @objc public var zoomToCursor: Bool {
            get { orbit.zoomToCursor }
            set { orbit.zoomToCursor = newValue }
        }
        @objc public var cursorStyle: TSWOrbitCursorStyle {
            get { TSWOrbitCursorStyle(value: orbit.cursorStyle) }
            set { orbit.cursorStyle = newValue.value }
        }
        @objc public func update() -> Bool { orbit.update(deltaTime: nil) }
        @objc(updateDeltaTime:) public func update(deltaTime: Float) -> Bool { orbit.update(deltaTime: deltaTime) }
        @objc public func reset() { orbit.reset() }
        @objc public func saveState() { orbit.saveState() }
        @objc public func getPolarAngle() -> Float { orbit.getPolarAngle() }
        @objc public func getAzimuthalAngle() -> Float { orbit.getAzimuthalAngle() }
        @objc public func getDistance() -> Float { orbit.getDistance() }
        @objc(panDeltaX:deltaY:) public func pan(_ dx: Float, _ dy: Float) { orbit.pan(dx, dy) }
        @objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int) {
            orbit.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
        }
        @objc(pointerMoveX:y:) public func pointerMove(x: Float, y: Float) {
            orbit.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
        }
        @objc(pointerUpX:y:button:) public func pointerUp(x: Float, y: Float, button: Int) {
            orbit.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
        }
        @objc(wheelX:y:deltaY:) public func wheel(x: Float, y: Float, deltaY: Float) {
            orbit.handleWheel(ControlsWheelEvent(clientX: x, clientY: y, deltaY: deltaY))
        }
        @objc(keyDownCode:) public func keyDown(code: String) {
            orbit.handleKeyDown(ControlsKeyEvent(key: code, code: code))
        }
        @objc(keyUpCode:) public func keyUp(code: String) {
            orbit.handleKeyUp(ControlsKeyEvent(key: code, code: code))
        }
    }

    @objc(TSWMapControls)
    public final class TSWMapControls: TSWOrbitControls {
        @objc(initWithObject:host:)
        public init(object: TSWObject3D, host: TSWControlsHost?) {
            super.init(controls: MapControls(object.object, host))
        }
    }

    @objc(TSWObjectControls)
    public class TSWObjectControls: NSObject {
        let controls: Controls
        init(controls: Controls) {
            self.controls = controls
            super.init()
        }
    }

    @objc(TSWArcballControls)
    public final class TSWArcballControls: TSWObjectControls {
        private var arcball: ArcballControls { controls as! ArcballControls }
        @objc(initWithCamera:host:scene:)
        public init(camera: TSWPerspectiveCamera, host: TSWControlsHost?, scene: TSWScene?) {
            super.init(controls: ArcballControls(camera.camera, host, scene?.scene))
        }
        @objc public var enableAnimations: Bool {
            get { arcball.enableAnimations }
            set { arcball.enableAnimations = newValue }
        }
        @objc public var enableGrid: Bool {
            get { arcball.enableGrid }
            set { arcball.enableGrid = newValue }
        }
        @objc public var scaleFactor: Float {
            get { arcball.scaleFactor }
            set { arcball.scaleFactor = newValue }
        }
        @objc public var target: TSWVector3 {
            get { TSWVector3(value: arcball.target) }
            set { arcball.target.copy(newValue.value) }
        }
        @objc public func update() { arcball.update() }
        @objc public func reset() { arcball.reset() }
        @objc public func dispose() { arcball.dispose() }
        @objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int) {
            arcball.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
        }
        @objc(pointerMoveX:y:) public func pointerMove(x: Float, y: Float) {
            arcball.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
        }
        @objc(pointerUpX:y:button:) public func pointerUp(x: Float, y: Float, button: Int) {
            arcball.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
        }
        @objc(wheelX:y:deltaY:) public func wheel(x: Float, y: Float, deltaY: Float) {
            arcball.handleWheel(ControlsWheelEvent(clientX: x, clientY: y, deltaY: deltaY))
        }
    }

    @objc(TSWTransformControlsMode)
    public final class TSWTransformControlsMode: NSObject {
        let value: TransformControlsMode
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = TransformControlsMode(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .translate
                valid = false
            }
            super.init()
        }

        init(value: TransformControlsMode) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWTransformControlsMode) -> Bool {
            value == other.value
        }

        @objc public static var translate: TSWTransformControlsMode { TSWTransformControlsMode(value: .translate) }
        @objc public static var rotate: TSWTransformControlsMode { TSWTransformControlsMode(value: .rotate) }
        @objc public static var scale: TSWTransformControlsMode { TSWTransformControlsMode(value: .scale) }
    }

    @objc(TSWTransformControlsSpace)
    public final class TSWTransformControlsSpace: NSObject {
        let value: TransformControlsSpace
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = TransformControlsSpace(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .world
                valid = false
            }
            super.init()
        }

        init(value: TransformControlsSpace) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWTransformControlsSpace) -> Bool {
            value == other.value
        }

        @objc public static var world: TSWTransformControlsSpace { TSWTransformControlsSpace(value: .world) }
        @objc public static var local: TSWTransformControlsSpace { TSWTransformControlsSpace(value: .local) }
    }

    @objc(TSWTransformControlsAxis)
    public final class TSWTransformControlsAxis: NSObject {
        let value: TransformControlsAxis
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = TransformControlsAxis(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .x
                valid = false
            }
            super.init()
        }

        init(value: TransformControlsAxis) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWTransformControlsAxis) -> Bool {
            value == other.value
        }

        @objc public static var x: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .x) }
        @objc public static var y: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .y) }
        @objc public static var z: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .z) }
        @objc public static var xy: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .xy) }
        @objc public static var yz: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .yz) }
        @objc public static var xz: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .xz) }
        @objc public static var xyz: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .xyz) }
        @objc public static var e: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .e) }
        @objc public static var xyze: TSWTransformControlsAxis { TSWTransformControlsAxis(value: .xyze) }
    }

    @objc(TSWTransformControls)
    public final class TSWTransformControls: NSObject {
        let controls: TransformControls
        @objc(initWithCamera:host:)
        public init(camera: TSWPerspectiveCamera, host: TSWControlsHost?) {
            controls = TransformControls(camera.camera, host)
            super.init()
        }
        @objc public var enabled: Bool {
            get { controls.enabled }
            set { controls.enabled = newValue }
        }
        @objc public var mode: TSWTransformControlsMode {
            get { TSWTransformControlsMode(value: controls.mode) }
            set { controls.mode = newValue.value }
        }
        @objc public var space: TSWTransformControlsSpace {
            get { TSWTransformControlsSpace(value: controls.space) }
            set { controls.space = newValue.value }
        }
        @objc public var axis: TSWTransformControlsAxis? {
            get { controls.axis.map { TSWTransformControlsAxis(value: $0) } }
            set { controls.axis = newValue?.value }
        }
        @objc public var size: Float {
            get { controls.size }
            set { controls.size = newValue }
        }
        @objc public var translationSnap: Float {
            get { controls.translationSnap ?? 0 }
            set { controls.translationSnap = newValue }
        }
        @objc public var rotationSnap: Float {
            get { controls.rotationSnap ?? 0 }
            set { controls.rotationSnap = newValue }
        }
        @objc public var scaleSnap: Float {
            get { controls.scaleSnap ?? 0 }
            set { controls.scaleSnap = newValue }
        }
        @objc public var dragging: Bool { controls.dragging }
        @objc(attach:) public func attach(_ object: TSWObject3D) { controls.attach(object.object) }
        @objc public func detach() { controls.detach() }
        @objc public func reset() { controls.reset() }
        @objc public func getHelper() -> TSWObject3D { TSWObject3D(object: controls.getHelper()) }
        @objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int) {
            controls.pointerDown(Vector2(x, y), button: button)
        }
        @objc(pointerMoveX:y:button:) public func pointerMove(x: Float, y: Float, button: Int) {
            controls.pointerMove(Vector2(x, y), button: button)
        }
        @objc(pointerUpButton:) public func pointerUp(button: Int) {
            controls.pointerUp(button: button)
        }
    }

    @objc(TSWPointerLockControls)
    public final class TSWPointerLockControls: TSWObjectControls {
        private var pointerLock: PointerLockControls { controls as! PointerLockControls }
        @objc(initWithObject:host:)
        public init(object: TSWObject3D, host: TSWControlsHost?) {
            super.init(controls: PointerLockControls(object.object, host))
        }
        @objc public var isLocked: Bool { pointerLock.isLocked }
        @objc public var pointerSpeed: Float {
            get { pointerLock.pointerSpeed }
            set { pointerLock.pointerSpeed = newValue }
        }
        @objc public var minPolarAngle: Float {
            get { pointerLock.minPolarAngle }
            set { pointerLock.minPolarAngle = newValue }
        }
        @objc public var maxPolarAngle: Float {
            get { pointerLock.maxPolarAngle }
            set { pointerLock.maxPolarAngle = newValue }
        }
        @objc public func lock() { pointerLock.lock() }
        @objc public func unlock() { pointerLock.unlock() }
        @objc public func getObject() -> TSWObject3D { TSWObject3D(object: pointerLock.object) }
        @objc public func moveForward(_ distance: Float) { pointerLock.moveForward(distance) }
        @objc public func moveRight(_ distance: Float) { pointerLock.moveRight(distance) }
    }

    @objc(TSWFlyControls)
    public final class TSWFlyControls: TSWObjectControls {
        private var fly: FlyControls { controls as! FlyControls }
        @objc(initWithObject:host:)
        public init(object: TSWObject3D, host: TSWControlsHost?) {
            super.init(controls: FlyControls(object.object, host))
        }
        @objc public var movementSpeed: Float {
            get { fly.movementSpeed }
            set { fly.movementSpeed = newValue }
        }
        @objc public var rollSpeed: Float {
            get { fly.rollSpeed }
            set { fly.rollSpeed = newValue }
        }
        @objc public var dragToLook: Bool {
            get { fly.dragToLook }
            set { fly.dragToLook = newValue }
        }
        @objc public var autoForward: Bool {
            get { fly.autoForward }
            set { fly.autoForward = newValue }
        }
        @objc(updateDeltaTime:) public func update(_ delta: Float) { fly.update(delta) }
        @objc(keyDownCode:) public func keyDown(code: String) {
            fly.handleKeyDown(ControlsKeyEvent(key: code, code: code))
        }
        @objc(keyUpCode:) public func keyUp(code: String) { fly.handleKeyUp(ControlsKeyEvent(key: code, code: code)) }
    }

    @objc(TSWFirstPersonControls)
    public final class TSWFirstPersonControls: TSWObjectControls {
        private var firstPerson: FirstPersonControls { controls as! FirstPersonControls }
        @objc(initWithObject:host:)
        public init(object: TSWObject3D, host: TSWControlsHost?) {
            super.init(controls: FirstPersonControls(object.object, host))
        }
        @objc public var movementSpeed: Float {
            get { firstPerson.movementSpeed }
            set { firstPerson.movementSpeed = newValue }
        }
        @objc public var lookSpeed: Float {
            get { firstPerson.lookSpeed }
            set { firstPerson.lookSpeed = newValue }
        }
        @objc public var activeLook: Bool {
            get { firstPerson.activeLook }
            set { firstPerson.activeLook = newValue }
        }
        @objc public var constrainVertical: Bool {
            get { firstPerson.constrainVertical }
            set { firstPerson.constrainVertical = newValue }
        }
        @objc(updateDeltaTime:) public func update(_ delta: Float) { firstPerson.update(delta) }
        @objc(keyDownCode:) public func keyDown(code: String) {
            firstPerson.handleKeyDown(ControlsKeyEvent(key: code, code: code))
        }
        @objc(keyUpCode:) public func keyUp(code: String) {
            firstPerson.handleKeyUp(ControlsKeyEvent(key: code, code: code))
        }
    }

    @objc(TSWTrackballControls)
    public final class TSWTrackballControls: TSWObjectControls {
        private var trackball: TrackballControls { controls as! TrackballControls }
        @objc(initWithObject:host:)
        public init(object: TSWObject3D, host: TSWControlsHost?) {
            super.init(controls: TrackballControls(object.object, host))
        }
        @objc public var target: TSWVector3 {
            get { TSWVector3(value: trackball.target) }
            set { trackball.target.copy(newValue.value) }
        }
        @objc public var rotateSpeed: Float {
            get { trackball.rotateSpeed }
            set { trackball.rotateSpeed = newValue }
        }
        @objc public var zoomSpeed: Float {
            get { trackball.zoomSpeed }
            set { trackball.zoomSpeed = newValue }
        }
        @objc public var panSpeed: Float {
            get { trackball.panSpeed }
            set { trackball.panSpeed = newValue }
        }
        @objc public var staticMoving: Bool {
            get { trackball.staticMoving }
            set { trackball.staticMoving = newValue }
        }
        @objc public var minDistance: Float {
            get { trackball.minDistance }
            set { trackball.minDistance = newValue }
        }
        @objc public var maxDistance: Float {
            get { trackball.maxDistance }
            set { trackball.maxDistance = newValue }
        }
        @objc public func update() { trackball.update() }
        @objc public func reset() { trackball.reset() }
        @objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int) {
            trackball.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
        }
        @objc(pointerMoveX:y:) public func pointerMove(x: Float, y: Float) {
            trackball.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
        }
        @objc(pointerUpX:y:button:) public func pointerUp(x: Float, y: Float, button: Int) {
            trackball.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
        }
        @objc(wheelX:y:deltaY:) public func wheel(x: Float, y: Float, deltaY: Float) {
            trackball.handleWheel(ControlsWheelEvent(clientX: x, clientY: y, deltaY: deltaY))
        }
    }

    @objc(TSWDragControls)
    public final class TSWDragControls: TSWObjectControls {
        private var drag: DragControls { controls as! DragControls }
        @objc(initWithObjects:camera:host:)
        public init(objects: [TSWObject3D], camera: TSWPerspectiveCamera, host: TSWControlsHost?) {
            super.init(controls: DragControls(objects.map(\.object), camera.camera, host))
        }
        @objc public var recursive: Bool {
            get { drag.recursive }
            set { drag.recursive = newValue }
        }
        @objc public var transformGroup: Bool {
            get { drag.transformGroup }
            set { drag.transformGroup = newValue }
        }
        @objc public var enabled: Bool {
            get { drag.enabled }
            set { drag.enabled = newValue }
        }
        @objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int) {
            drag.handlePointerDown(ControlsPointerEvent(clientX: x, clientY: y, button: button, buttons: 1))
        }
        @objc(pointerMoveX:y:) public func pointerMove(x: Float, y: Float) {
            drag.handlePointerMove(ControlsPointerEvent(clientX: x, clientY: y, buttons: 1))
        }
        @objc(pointerUpX:y:button:) public func pointerUp(x: Float, y: Float, button: Int) {
            drag.handlePointerUp(ControlsPointerEvent(clientX: x, clientY: y, button: button))
        }
    }
#endif
