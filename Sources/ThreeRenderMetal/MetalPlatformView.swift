import Metal
import MetalKit
import QuartzCore
import ThreeMath
import ThreeObjects

/// A `MetalCanvas` backed by an `MTKView`.
///
/// The view owns its drawable and multisample configuration; the canvas hands the view's
/// current render pass descriptor to `MetalRenderer` and presents the acquired drawable.
@MainActor
public final class MTKViewCanvas: MetalCanvas {
    /// The underlying MetalKit view.
    public let view: MTKView

    /// Creates a canvas backed by an existing MetalKit view.
    public init(view: MTKView) {
        self.view = view
    }

    /// The drawable size in pixels.
    public var drawableSize: CGSize {
        get { view.drawableSize }
        set { view.drawableSize = newValue }
    }

    /// The color attachment pixel format of the view.
    public var pixelFormat: MTLPixelFormat { view.colorPixelFormat }

    /// The multisample sample count of the view.
    public var sampleCount: Int { view.sampleCount }

    /// Returns the view's current render pass descriptor configured with the clear color.
    public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        guard let descriptor = view.currentRenderPassDescriptor else { return nil }
        descriptor.colorAttachments[0].loadAction = .clear
        descriptor.colorAttachments[0].clearColor = clearColor
        return descriptor
    }

    /// Presents the drawable associated with the latest render pass descriptor.
    public func present(commandBuffer: any MTLCommandBuffer) {
        guard let drawable = view.currentDrawable else { return }
        commandBuffer.present(drawable)
    }
}

/// A MetalKit view configured for ThreeSwift rendering, lifecycle-aware frame pacing, and input events.
///
/// The view supports native touch, mouse, keyboard, scroll, pinch, and rotation events on
/// iOS and macOS and forwards them as `MetalViewEvent` values through `eventHandler`.
@MainActor
open class PlatformMetalView: MTKView {
    /// Receives normalized pointer, key, scroll, and gesture events from the view.
    public var eventHandler: ((MetalViewEvent) -> Void)?

    /// Called whenever the drawable size changes in pixels.
    public var onDrawableSizeChange: ((CGSize) -> Void)?

    /// Called when display scaling, refresh rate, display count, or Reduce Motion traits change.
    public var onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)?

    /// The latest display, refresh-rate, and accessibility traits for the view.
    public private(set) var displayTraits = MetalDisplayTraits()

#if canImport(AppKit)
    private var trackingArea: NSTrackingArea?
    private var screenObserver: NSObjectProtocol?
#endif

    /// Creates a platform view with the supplied frame and Metal device.
    public override init(frame frameRect: CGRect, device: (any MTLDevice)?) {
        super.init(frame: frameRect, device: device)
        configureView()
    }

    /// Creates a platform view from an archive.
    public required init(coder: NSCoder) {
        super.init(coder: coder)
        configureView()
    }

    private func configureView() {
        colorPixelFormat = .bgra8Unorm_srgb
        depthStencilPixelFormat = .depth32Float
        framebufferOnly = true
        isPaused = true
        enableSetNeedsDisplay = false
        autoResizeDrawable = true
        preferredFramesPerSecond = 60
        if let device, device.supportsTextureSampleCount(4) {
            sampleCount = 4
        } else {
            sampleCount = 1
        }
        _ = refreshDisplayTraits()
#if canImport(UIKit)
        isMultipleTouchEnabled = true
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        addGestureRecognizer(pinch)
        let rotation = UIRotationGestureRecognizer(target: self, action: #selector(handleRotation(_:)))
        addGestureRecognizer(rotation)
#endif
    }

    /// Refreshes Retina scale, ProMotion refresh rate, display count, and Reduce Motion traits.
    ///
    /// Updates `preferredFramesPerSecond` from the traits and invokes `onDisplayTraitsChange`
    /// when the traits differ from the previous snapshot.
    @discardableResult
    public func refreshDisplayTraits() -> MetalDisplayTraits {
        let traits = MetalDisplayTraits.current
        let changed = traits != displayTraits
        displayTraits = traits
        preferredFramesPerSecond = traits.preferredFramesPerSecond
        if changed {
            onDisplayTraitsChange?(traits)
        }
        return traits
    }

#if canImport(UIKit)
    public override func didMoveToWindow() {
        super.didMoveToWindow()
        updateDrawableSize()
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        updateDrawableSize()
    }

    private func updateDrawableSize() {
        let traits = refreshDisplayTraits()
        let scale = CGFloat(traits.pixelScale > 0 ? traits.pixelScale : Double(contentScaleFactor))
        let size = CGSize(
            width: max(1, (bounds.width * scale).rounded()),
            height: max(1, (bounds.height * scale).rounded())
        )
        if drawableSize != size {
            drawableSize = size
            onDrawableSizeChange?(size)
        }
    }

    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        emitTouches(touches, phase: .began)
    }

    public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        emitTouches(touches, phase: .moved)
    }

    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        emitTouches(touches, phase: .ended)
    }

    public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        emitTouches(touches, phase: .cancelled)
    }

    public override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            if let key = press.key {
                emitKey(key, phase: .down)
            }
        }
    }

    public override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            if let key = press.key {
                emitKey(key, phase: .up)
            }
        }
    }

    private func emitTouches(_ touches: Set<UITouch>, phase: MetalPointerEvent.Phase) {
        let scale = window?.screen.scale ?? contentScaleFactor
        for touch in touches {
            let location = touch.location(in: self)
            let event = MetalPointerEvent(
                phase: phase,
                location: metalPoint(location),
                pixelLocation: metalPoint(location, scale: scale),
                button: .primary,
                timestamp: touch.timestamp,
                pointerId: touch.hashValue,
                pressure: Double(touch.force)
            )
            eventHandler?(.pointer(event))
        }
    }

    private func emitKey(_ key: UIKey, phase: MetalKeyEvent.Phase) {
        let event = MetalKeyEvent(
            phase: phase,
            keyCode: key.keyCode.rawValue,
            characters: key.characters,
            modifiers: metalModifiers(from: key.modifierFlags)
        )
        eventHandler?(.key(event))
    }

    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        let location = gesture.location(in: self)
        let scale = window?.screen.scale ?? contentScaleFactor
        let event = MetalGestureEvent(
            kind: .pinch,
            value: Double(gesture.scale),
            location: metalPoint(location),
            pixelLocation: metalPoint(location, scale: scale),
            isActive: gesture.state == .began || gesture.state == .changed,
            timestamp: CACurrentMediaTime()
        )
        eventHandler?(.gesture(event))
    }

    @objc private func handleRotation(_ gesture: UIRotationGestureRecognizer) {
        let location = gesture.location(in: self)
        let scale = window?.screen.scale ?? contentScaleFactor
        let event = MetalGestureEvent(
            kind: .rotate,
            value: Double(gesture.rotation),
            location: metalPoint(location),
            pixelLocation: metalPoint(location, scale: scale),
            isActive: gesture.state == .began || gesture.state == .changed,
            timestamp: CACurrentMediaTime()
        )
        eventHandler?(.gesture(event))
    }

    private func metalModifiers(from flags: UIKeyModifierFlags) -> MetalModifiers {
        var result: MetalModifiers = []
        if flags.contains(.shift) { result.insert(.shift) }
        if flags.contains(.control) { result.insert(.control) }
        if flags.contains(.alternate) { result.insert(.option) }
        if flags.contains(.command) { result.insert(.command) }
        if flags.contains(.alphaShift) { result.insert(.capsLock) }
        return result
    }
#elseif canImport(AppKit)
    public override var acceptsFirstResponder: Bool { true }
    public override var isOpaque: Bool { true }

    public override func layout() {
        super.layout()
        updateDrawableSize()
    }

    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.acceptsMouseMovedEvents = true
        updateTrackingAreas()
        observeScreenChanges()
        updateDrawableSize()
    }

    public override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        updateDrawableSize()
    }

    private func observeScreenChanges() {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
            self.screenObserver = nil
        }
        guard let window else { return }
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didChangeScreenNotification,
            object: window,
            queue: nil
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                _ = self?.refreshDisplayTraits()
                self?.updateDrawableSize()
            }
        }
    }

    public override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea {
            removeTrackingArea(trackingArea)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.activeInKeyWindow, .mouseMoved, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    private func updateDrawableSize() {
        let traits = refreshDisplayTraits()
        let scale = CGFloat(traits.pixelScale > 0 ? traits.pixelScale : Double(window?.backingScaleFactor ?? 1))
        let size = CGSize(
            width: max(1, (bounds.width * scale).rounded()),
            height: max(1, (bounds.height * scale).rounded())
        )
        if drawableSize != size {
            drawableSize = size
            onDrawableSizeChange?(size)
        }
    }

    public override func mouseDown(with event: NSEvent) {
        emitMouse(event, phase: .began, button: .primary)
    }

    public override func mouseDragged(with event: NSEvent) {
        emitMouse(event, phase: .moved, button: .primary)
    }

    public override func mouseUp(with event: NSEvent) {
        emitMouse(event, phase: .ended, button: .primary)
    }

    public override func rightMouseDown(with event: NSEvent) {
        emitMouse(event, phase: .began, button: .secondary)
    }

    public override func rightMouseDragged(with event: NSEvent) {
        emitMouse(event, phase: .moved, button: .secondary)
    }

    public override func rightMouseUp(with event: NSEvent) {
        emitMouse(event, phase: .ended, button: .secondary)
    }

    public override func otherMouseDown(with event: NSEvent) {
        emitMouse(event, phase: .began, button: .middle)
    }

    public override func otherMouseDragged(with event: NSEvent) {
        emitMouse(event, phase: .moved, button: .middle)
    }

    public override func otherMouseUp(with event: NSEvent) {
        emitMouse(event, phase: .ended, button: .middle)
    }

    public override func mouseMoved(with event: NSEvent) {
        emitMouse(event, phase: .hover, button: .none)
    }

    public override func scrollWheel(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)
        let scale = window?.backingScaleFactor ?? 1
        let scroll = MetalScrollEvent(
            location: metalPoint(location),
            pixelLocation: metalPoint(location, scale: scale),
            deltaX: Double(event.scrollingDeltaX),
            deltaY: Double(event.scrollingDeltaY),
            isPrecise: event.hasPreciseScrollingDeltas,
            modifiers: metalModifiers(from: event.modifierFlags),
            timestamp: event.timestamp
        )
        eventHandler?(.scroll(scroll))
    }

    public override func magnify(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)
        let scale = window?.backingScaleFactor ?? 1
        let gesture = MetalGestureEvent(
            kind: .pinch,
            value: Double(event.magnification),
            location: metalPoint(location),
            pixelLocation: metalPoint(location, scale: scale),
            isActive: event.phase == .began || event.phase == .changed,
            timestamp: event.timestamp
        )
        eventHandler?(.gesture(gesture))
    }

    public override func rotate(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)
        let scale = window?.backingScaleFactor ?? 1
        let gesture = MetalGestureEvent(
            kind: .rotate,
            value: Double(event.rotation),
            location: metalPoint(location),
            pixelLocation: metalPoint(location, scale: scale),
            isActive: event.phase == .began || event.phase == .changed,
            timestamp: event.timestamp
        )
        eventHandler?(.gesture(gesture))
    }

    public override func keyDown(with event: NSEvent) {
        emitKey(event, phase: .down)
    }

    public override func keyUp(with event: NSEvent) {
        emitKey(event, phase: .up)
    }

    private func emitMouse(_ event: NSEvent, phase: MetalPointerEvent.Phase, button: MetalPointerButton) {
        let location = convert(event.locationInWindow, from: nil)
        let scale = window?.backingScaleFactor ?? 1
        let pointer = MetalPointerEvent(
            phase: phase,
            location: metalPoint(location),
            pixelLocation: metalPoint(location, scale: scale),
            button: button,
            modifiers: metalModifiers(from: event.modifierFlags),
            timestamp: event.timestamp,
            pointerId: event.buttonNumber,
            pressure: Double(event.pressure)
        )
        eventHandler?(.pointer(pointer))
    }

    private func emitKey(_ event: NSEvent, phase: MetalKeyEvent.Phase) {
        let key = MetalKeyEvent(
            phase: phase,
            keyCode: Int(event.keyCode),
            characters: event.charactersIgnoringModifiers ?? event.characters ?? "",
            isRepeat: event.isARepeat,
            modifiers: metalModifiers(from: event.modifierFlags),
            timestamp: event.timestamp
        )
        eventHandler?(.key(key))
    }

    private func metalModifiers(from flags: NSEvent.ModifierFlags) -> MetalModifiers {
        var result: MetalModifiers = []
        if flags.contains(.shift) { result.insert(.shift) }
        if flags.contains(.control) { result.insert(.control) }
        if flags.contains(.option) { result.insert(.option) }
        if flags.contains(.command) { result.insert(.command) }
        if flags.contains(.capsLock) { result.insert(.capsLock) }
        if flags.contains(.function) { result.insert(.function) }
        return result
    }
#endif

    private func metalPoint(_ point: CGPoint, scale: CGFloat = 1) -> MetalPoint {
        MetalPoint(x: Double(point.x * scale), y: Double(point.y * scale))
    }
}

/// A Metal render host that drives a `PlatformMetalView`, a `MetalRenderer`, and app lifecycle events.
///
/// Start the host with `start()` to enable frame display and lifecycle observation, then stop it
/// with `stop()` or `dispose()`. Lifecycle changes automatically pause rendering while inactive
/// or in the background and resume it when the app becomes active.
@MainActor
public final class MetalRenderHost: NSObject, MTKViewDelegate {
    /// The managed platform view.
    public let view: PlatformMetalView

    /// The canvas bridging the view to the renderer.
    public let canvas: MTKViewCanvas

    /// The renderer drawing into the view.
    public let renderer: MetalRenderer

    /// The application lifecycle monitor driving pause and resume behavior.
    public let lifecycle: MetalAppLifecycle

    /// The scene rendered each frame, if set.
    public var scene: Scene?

    /// The camera used to render the scene each frame, if set.
    public var camera: Camera?

    /// An optional callback invoked on the main actor once per frame with the frame timestamp.
    public var onFrame: ((CFTimeInterval) -> Void)?

    /// The actor recording frame timing information for this host.
    public let frameMetrics: MetalFrameMetricsRecorder

    /// An optional callback invoked when a memory warning should release disposable resources.
    public var onMemoryWarning: (() -> Void)?

    /// An optional callback invoked when screen parameters or orientation changes.
    public var onDisplayConfigurationChange: (() -> Void)?

    /// An optional callback invoked when display traits change.
    public var onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)?

    /// An optional callback invoked when the Reduce Motion accessibility setting changes.
    public var onReduceMotionChange: ((Bool) -> Void)?

    /// The latest display traits observed by the host.
    public private(set) var displayTraits: MetalDisplayTraits

    /// Whether frame drawing is currently enabled.
    public private(set) var isStarted = false

    private var lifecycleTask: Task<Void, Never>?

    /// Creates a render host for the supplied platform view.
    public init(
        view: PlatformMetalView,
        parameters: MetalRenderer.Parameters = MetalRenderer.Parameters(antialias: true),
        lifecycle: MetalAppLifecycle? = nil
    ) throws {
        self.view = view
        self.canvas = MTKViewCanvas(view: view)
        self.frameMetrics = MetalFrameMetricsRecorder()
        if view.device?.supportsTextureSampleCount(4) == true {
            view.sampleCount = parameters.antialias ? 4 : 1
        } else {
            view.sampleCount = 1
        }
        self.renderer = try MetalRenderer(canvas: canvas, parameters: parameters)
        self.lifecycle = lifecycle ?? MetalAppLifecycle()
        self.displayTraits = view.displayTraits
        super.init()
        view.delegate = self
        view.onDisplayTraitsChange = { [weak self] traits in
            guard let self else { return }
            self.displayTraits = traits
            self.onDisplayTraitsChange?(traits)
        }
    }

    /// Starts frame display and lifecycle observation.
    public func start() {
        guard !isStarted else { return }
        isStarted = true
        view.refreshDisplayTraits()
        displayTraits = view.displayTraits
        if lifecycle.state == .active {
            view.isPaused = false
        }
        let lifecycle = self.lifecycle
        lifecycleTask = Task { [weak self] in
            for await event in lifecycle.events {
                guard let self, !Task.isCancelled else { break }
                self.handle(lifecycleEvent: event)
            }
        }
    }

    /// Stops frame display and cancels lifecycle observation.
    public func stop() {
        guard isStarted else { return }
        isStarted = false
        view.isPaused = true
        lifecycleTask?.cancel()
        lifecycleTask = nil
    }

    /// Stops rendering, cancels observation, stops lifecycle notifications, and releases Metal caches.
    public func dispose() {
        stop()
        lifecycle.stop()
        renderer.dispose()
        view.delegate = nil
    }

    private func handle(lifecycleEvent event: MetalAppLifecycle.Event) {
        switch event {
        case .stateChanged(let state):
            switch state {
            case .active:
                if isStarted {
                    view.isPaused = false
                }
            case .inactive, .background, .terminated:
                view.isPaused = true
            }
        case .memoryWarning:
            onMemoryWarning?()
        case .displayConfigurationChanged:
            displayTraits = view.refreshDisplayTraits()
            onDisplayConfigurationChange?()
        case .reduceMotionChanged(let enabled):
            displayTraits = view.refreshDisplayTraits()
            onReduceMotionChange?(enabled)
        }
    }

    /// Forwards drawable size changes to the renderer.
    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        renderer.setSize(width: max(1, Int(size.width.rounded())), height: max(1, Int(size.height.rounded())))
    }

    /// Renders the current scene and camera into the view's drawable.
    public func draw(in view: MTKView) {
        let timestamp = CACurrentMediaTime()
        onFrame?(timestamp)
        let recorder = frameMetrics
        Task {
            await recorder.record(timestamp)
        }
        guard let scene, let camera else { return }
        renderer.render(scene, camera)
    }

    /// Returns the current frame timing statistics.
    public func metricsSnapshot() async -> MetalFrameMetrics {
        await frameMetrics.snapshot()
    }
}
