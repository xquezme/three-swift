import CoreGraphics
import Dispatch
import Foundation
import QuartzCore
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

final class HTMLViewTexture: Texture {
    let dom: AnyObject

    init(dom: AnyObject) {
        self.dom = dom
        super.init()
        configure()
    }

    required init() {
        self.dom = HTMLPlaceholderView()
        super.init()
        configure()
    }

    private func configure() {
        anisotropy = 16
        colorSpace = SRGBColorSpace
        minFilter = LinearFilter
        magFilter = LinearFilter
        generateMipmaps = false
        image = Self.snapshot(dom)
        needsUpdate = true
    }

    func update() {
        image = Self.snapshot(dom)
        needsUpdate = true
    }

    func dispatch(_ event: Event) {
        guard let x = event.value("x", as: Float.self), let y = event.value("y", as: Float.self) else { return }
        Self.forward(event.type, x: x, y: y, to: dom)
    }

    static func snapshot(_ view: AnyObject) -> ImageSource {
        #if os(macOS)
            if let view = view as? NSView {
                let nsView = view
                nonisolated(unsafe) var width = 1
                nonisolated(unsafe) var height = 1
                nonisolated(unsafe) var captured: CGImage?
                performOnMain {
                    width = Swift.max(1, Int(nsView.bounds.width.rounded()))
                    height = Swift.max(1, Int(nsView.bounds.height.rounded()))
                    if let rep = nsView.bitmapImageRepForCachingDisplay(in: nsView.bounds) {
                        nsView.cacheDisplay(in: nsView.bounds, to: rep)
                        captured = rep.cgImage
                    }
                }
                if let captured {
                    return .cgImage(captured)
                }
                return fallback(width: width, height: height)
            }
        #elseif os(iOS)
            if let view = view as? UIView {
                nonisolated(unsafe) let uiView = view
                nonisolated(unsafe) var width = 1
                nonisolated(unsafe) var height = 1
                nonisolated(unsafe) var captured: CGImage?
                performOnMain {
                    let bounds = uiView.bounds
                    width = Swift.max(1, Int(bounds.width.rounded()))
                    height = Swift.max(1, Int(bounds.height.rounded()))
                    let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
                    let rendered = renderer.image { _ in
                        uiView.drawHierarchy(in: uiView.bounds, afterScreenUpdates: false)
                    }
                    captured = rendered.cgImage
                }
                if let captured {
                    return .cgImage(captured)
                }
                return fallback(width: width, height: height)
            }
        #endif
        return fallback(width: 1, height: 1)
    }

    private static func fallback(width: Int, height: Int) -> ImageSource {
        let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )
        if let image = context?.makeImage() {
            return .cgImage(image)
        }
        return .data(Data(repeating: 0, count: width * height * 4), width: width, height: height)
    }

    static func forward(_ type: String, x: Float, y: Float, to element: AnyObject) {
        #if os(macOS)
            guard let view = element as? NSView else { return }
            let nsView = view
            performOnMain {
                let px = CGFloat(x)
                let py = nsView.isFlipped ? CGFloat(y) : nsView.bounds.height - CGFloat(y)
                let point = NSPoint(x: px, y: py)
                guard let target = nsView.hitTest(point) else { return }
                if type == "click", let button = target as? NSButton {
                    button.performClick(nil)
                    return
                }
                let eventType: NSEvent.EventType =
                    type == "mousedown" ? .leftMouseDown : type == "mouseup" ? .leftMouseUp : .mouseMoved
                if let event = NSEvent.mouseEvent(
                    with: eventType,
                    location: point,
                    modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: nsView.window?.windowNumber ?? 0,
                    context: nil,
                    eventNumber: 0,
                    clickCount: 1,
                    pressure: 1,
                ) {
                    switch eventType {
                    case .leftMouseDown: target.mouseDown(with: event)
                    case .leftMouseUp: target.mouseUp(with: event)
                    default: target.mouseMoved(with: event)
                    }
                }
            }
        #elseif os(iOS)
            guard let view = element as? UIView else { return }
            nonisolated(unsafe) let uiView = view
            performOnMain {
                let point = CGPoint(x: CGFloat(x), y: CGFloat(y))
                guard let target = uiView.hitTest(point, with: nil) else { return }
                if type == "click", let control = target as? UIControl {
                    control.sendActions(for: .touchUpInside)
                }
            }
        #else
            _ = type
            _ = x
            _ = y
            _ = element
        #endif
    }

    private static func performOnMain(_ body: @MainActor () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated(body)
        } else {
            DispatchQueue.main.sync {
                MainActor.assumeIsolated(body)
            }
        }
    }

    override func dispose() {
        super.dispose()
    }
}

/// Renders a native platform view onto a textured plane mesh.
///
/// Native Swift equivalent: the DOM element is an `NSView` on macOS or a `UIView`
/// on iOS, captured into a `CGImage` texture and forwarded pointer events.
///
/// ```js
/// const mesh = new HTMLMesh( domElement );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let mesh = HTMLMesh(dom: view)
/// scene.add(mesh)
/// ```
public final class HTMLMesh: Mesh {
    private var htmlTexture: HTMLViewTexture
    private var listeners: [EventListener] = []
    private var dom: AnyObject

    /// Creates an HTML mesh displaying the given platform view.
    public init(dom: AnyObject) {
        self.dom = dom
        let texture = HTMLViewTexture(dom: dom)
        self.htmlTexture = texture
        let size = texture.image?.size ?? ImageDimensions(width: 1, height: 1, depth: 0)
        let geometry = PlaneGeometry(Float(size.width) * 0.001, Float(size.height) * 0.001)
        let material = MeshBasicMaterial()
        material.map = texture
        material.toneMapped = false
        material.transparent = true
        super.init()
        self.geometry = geometry
        self.material = material
        type = "HTMLMesh"
        bindEvents()
    }

    /// Creates an empty HTML mesh.
    public required init() {
        let placeholder = HTMLPlaceholderView()
        self.dom = placeholder
        let texture = HTMLViewTexture(dom: placeholder)
        self.htmlTexture = texture
        super.init()
        geometry = PlaneGeometry(0.001, 0.001)
        let material = MeshBasicMaterial()
        material.map = texture
        material.toneMapped = false
        material.transparent = true
        material.color = Color(0xffffff)
        self.material = material
        type = "HTMLMesh"
    }

    private func bindEvents() {
        for type in ["mousedown", "mousemove", "mouseup", "click"] {
            let listener = addEventListener(type) { [weak self] event in
                self?.htmlTexture.dispatch(event)
            }
            listeners.append(listener)
        }
    }

    /// Re-captures the platform view into the texture.
    public func update() {
        let image = HTMLViewTexture.snapshot(dom)
        htmlTexture.image = image
        htmlTexture.needsUpdate = true
        if let plane = geometry as? PlaneGeometry {
            plane.parameters.width = Float(image.size.width) * 0.001
            plane.parameters.height = Float(image.size.height) * 0.001
        }
    }

    /// Releases geometry, material, texture, and event listeners.
    public override func dispose() {
        super.dispose()
        let types = ["mousedown", "mousemove", "mouseup", "click"]
        for (index, type) in types.enumerated() where index < listeners.count {
            removeEventListener(type, listeners[index])
        }
        listeners.removeAll()
        geometry.dispose()
        material.dispose()
        htmlTexture.dispose()
    }
}

private final class HTMLPlaceholderView {}
