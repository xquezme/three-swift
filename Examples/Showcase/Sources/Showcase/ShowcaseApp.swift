import AppKit
import DemoTelemetry
import Observation
import SwiftUI
import ThreeSwift

@MainActor
final class ShowcaseAppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.applicationIconImage = DemoAppIcon.image()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.activate(ignoringOtherApps: true)
        Task { @MainActor in
            NSApplication.shared.activate(ignoringOtherApps: true)
            NSApplication.shared.windows.first?.makeKeyAndOrderFront(nil)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@MainActor
@Observable
final class ShowcaseModel {
    let rig: ShowcaseRig?
    let errorMessage: String?
    let metrics = DemoMetricsMonitor()

    init() {
        do {
            rig = try ShowcaseScene.build()
            errorMessage = nil
        } catch {
            rig = nil
            errorMessage = error.localizedDescription
        }
    }
}

struct ShowcaseUIApp: App {
    @NSApplicationDelegateAdaptor(ShowcaseAppDelegate.self) private var appDelegate

    var body: some SwiftUI.Scene {
        SwiftUI.WindowGroup("ThreeSwift Showcase") {
            ShowcaseRootView()
                .frame(minWidth: 960, minHeight: 600)
        }
    }
}

@MainActor
struct ShowcaseRootView: View {
    @State private var model = ShowcaseModel()

    var body: some View {
        if let rig = model.rig {
            MetalView(
                scene: rig.scene,
                camera: rig.camera,
                onHostReady: { [metrics = model.metrics] host in
                    rig.configureRenderer(host.renderer)
                    host.onFrame = { [weak rig, weak host] time in
                        rig?.animate(time)
                        if let rig, let host {
                            let size = host.canvas.drawableSize
                            if size.width > 0, size.height > 0 {
                                let aspect = size.width / size.height
                                if abs(rig.camera.aspect - aspect) > 0.0001 {
                                    rig.camera.aspect = aspect
                                    rig.camera.updateProjectionMatrix()
                                }
                            }
                        }
                        metrics.recordFrame(
                            timestamp: time,
                            gpuSeconds: 0,
                        )
                    }
                },
            )
            .ignoresSafeArea()
            .overlay(alignment: .topLeading) {
                DemoMetricsOverlay(monitor: model.metrics)
            }
        } else {
            Text(model.errorMessage ?? "Unable to start the showcase.")
                .foregroundStyle(.red)
                .padding()
        }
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
        ShowcaseUIApp.main()
    }
}
