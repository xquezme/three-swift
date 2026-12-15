import SwiftUI

/// Shared FPS, GPU, memory, and CPU load badge for the demo apps.
public struct DemoMetricsOverlay: View {
    private let monitor: DemoMetricsMonitor

    public init(monitor: DemoMetricsMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        Text(monitor.summary)
            .font(.system(.caption, design: .monospaced))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.black.opacity(0.6))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding(10)
            .allowsHitTesting(false)
    }
}
