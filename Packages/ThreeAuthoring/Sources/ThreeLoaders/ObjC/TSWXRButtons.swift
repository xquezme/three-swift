#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWXRButtonSession)
    @MainActor
    public final class TSWXRButtonSession: NSObject {
        let session: XRButtonSession
        public override init() {
            self.session = XRButtonSession()
            super.init()
        }
        @objc public var isEnded: Bool { session.isEnded }
        @objc public func end() { session.end() }
    }

    @objc(TSWXRButtonElement)
    @MainActor
    public final class TSWXRButtonElement: NSObject {
        let element: XRButtonElement
        init(element: XRButtonElement) {
            self.element = element
            super.init()
        }
        public override init() {
            self.element = XRButtonElement()
            super.init()
        }
        @objc public var title: String {
            get { element.title }
            set { element.title = newValue }
        }
        @objc public var enabled: Bool {
            get { element.enabled }
            set { element.enabled = newValue }
        }
        @objc public var opacity: Float {
            get { element.opacity }
            set { element.opacity = newValue }
        }
        @objc public func click() { element.click() }
    }

    @objc(TSWVRButton)
    @MainActor
    public final class TSWVRButton: NSObject {
        @objc(createButtonWithRenderer:sessionInit:) public static func createButton(
            renderer: TSWRenderer,
            sessionInit: [String: Any] = [:],
        ) -> TSWXRButtonElement {
            TSWXRButtonElement(element: VRButton.createButton(renderer: renderer.renderer, sessionInit: sessionInit))
        }
    }

    @objc(TSWARButton)
    @MainActor
    public final class TSWARButton: NSObject {
        @objc(createButtonWithRenderer:sessionInit:) public static func createButton(
            renderer: TSWRenderer,
            sessionInit: [String: Any] = [:],
        ) -> TSWXRButtonElement {
            TSWXRButtonElement(element: ARButton.createButton(renderer: renderer.renderer, sessionInit: sessionInit))
        }
    }

    @objc(TSWXRButton)
    @MainActor
    public final class TSWXRButton: NSObject {
        @objc(createButtonWithRenderer:sessionInit:) public static func createButton(
            renderer: TSWRenderer,
            sessionInit: [String: Any] = [:],
        ) -> TSWXRButtonElement {
            TSWXRButtonElement(element: XRButton.createButton(renderer: renderer.renderer, sessionInit: sessionInit))
        }
    }
#endif
