import AppKit
import Metal
import ThreeSwift

@MainActor
final class ShowcaseAppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?
    private var host: MetalRenderHost?
    private var rig: ShowcaseRig?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            NSAlert(error: ShowcaseError.noMetalDevice).runModal()
            NSApp.terminate(nil)
            return
        }

        let frame = NSRect(x: 0, y: 0, width: 1280, height: 800)
        let view = PlatformMetalView(frame: frame, device: device)
        let window = NSWindow(
            contentRect: frame,
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "ThreeSwift Showcase"
        window.contentView = view
        window.center()
        window.makeKeyAndOrderFront(nil)
        self.window = window

        do {
            let host = try MetalRenderHost(view: view, parameters: .init(antialias: true))
            let rig = ShowcaseScene.build()
            rig.configureRenderer(host.renderer)
            host.scene = rig.scene
            host.camera = rig.camera
            host.onFrame = { [weak rig] time in
                rig?.animate(time)
            }
            host.start()
            self.host = host
            self.rig = rig
        } catch {
            NSAlert(error: error).runModal()
            NSApp.terminate(nil)
            return
        }

        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationWillTerminate(_ notification: Notification) {
        host?.dispose()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct Showcase {
    @MainActor
    static func main() async throws {
        let arguments = CommandLine.arguments
        if let flagIndex = arguments.firstIndex(of: "--render") {
            let outputIndex = flagIndex + 1
            guard outputIndex < arguments.count else {
                fputs("Usage: Showcase --render <output.png>\n", stderr)
                exit(2)
            }
            let url = URL(fileURLWithPath: arguments[outputIndex])
            try await ShowcaseScene.render(to: url)
            print("Rendered \(url.path)")
            return
        }

        let app = NSApplication.shared
        let delegate = ShowcaseAppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        withExtendedLifetime(delegate) {
            app.run()
        }
    }
}
