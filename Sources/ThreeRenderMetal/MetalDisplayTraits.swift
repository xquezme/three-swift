import Foundation

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// A snapshot of display, scaling, refresh-rate, and accessibility environment traits.
///
/// Captures Retina/backing scale, native scale, ProMotion maximum refresh, connected display count,
/// current screen pixel and point dimensions, and Reduce Motion accessibility state.
///
/// ```js
/// // Three.js reads window.devicePixelRatio and matchMedia('(prefers-reduced-motion)');
/// // ThreeSwift exposes the platform values together as MetalDisplayTraits.
/// ```
///
/// ```swift
/// let traits = MetalDisplayTraits.current
/// let scale = traits.pixelScale
/// let reduceMotion = traits.isReduceMotionEnabled
/// ```
public struct MetalDisplayTraits: Sendable, Equatable {
    /// The number of logical points per pixel (Retina backing scale).
    public let pixelScale: Double

    /// The native scale of the current display.
    public let nativeScale: Double

    /// The maximum frames per second supported by the current display.
    public let maximumFramesPerSecond: Int

    /// The number of connected displays or screens.
    public let displayCount: Int

    /// Whether the Reduce Motion accessibility setting is enabled.
    public let isReduceMotionEnabled: Bool

    /// The current screen size in pixels.
    public let screenPixelSize: MetalPoint

    /// The current screen size in logical points.
    public let screenPointSize: MetalPoint

    /// The current display traits gathered from the active platform screen and accessibility state.
    @MainActor
    public static var current: MetalDisplayTraits {
#if canImport(UIKit)
        let screens = UIScreen.screens
        let screen = screens.first
        let scale = Double(screen?.scale ?? 1)
        let nativeScale = Double(screen?.nativeScale ?? CGFloat(scale))
        let maximumFramesPerSecond = screen?.maximumFramesPerSecond ?? 60
        let bounds = screen?.bounds.size ?? .zero
        let count = max(1, screens.count)
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
#elseif canImport(AppKit)
        let screens = NSScreen.screens
        let screen = screens.first ?? NSScreen.main
        let scale = Double(screen?.backingScaleFactor ?? 1)
        let nativeScale = Double(screen?.backingScaleFactor ?? 1)
        let maximumFramesPerSecond = screen?.maximumFramesPerSecond ?? 60
        let bounds = screen?.frame.size ?? .zero
        let count = max(0, screens.count)
        let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
#else
        let scale = 1.0
        let nativeScale = 1.0
        let maximumFramesPerSecond = 60
        let bounds = CGSize.zero
        let count = 1
        let reduceMotion = false
#endif
        return MetalDisplayTraits(
            pixelScale: scale,
            nativeScale: nativeScale,
            maximumFramesPerSecond: maximumFramesPerSecond,
            displayCount: count,
            isReduceMotionEnabled: reduceMotion,
            screenPixelSize: MetalPoint(
                x: Double(bounds.width) * scale,
                y: Double(bounds.height) * scale
            ),
            screenPointSize: MetalPoint(
                x: Double(bounds.width),
                y: Double(bounds.height)
            )
        )
    }

    /// Whether the current display supports ProMotion refresh rates of 120 Hz or higher.
    public var isProMotion: Bool {
        maximumFramesPerSecond >= 120
    }

    /// The preferred frame rate for rendering at the current display and motion setting.
    ///
    /// Returns the display maximum when motion is unrestricted, or at most 60 FPS when Reduce
    /// Motion is enabled.
    public var preferredFramesPerSecond: Int {
        let maximum = max(1, maximumFramesPerSecond)
        return isReduceMotionEnabled ? min(60, maximum) : maximum
    }

    /// Creates display traits with the supplied values.
    public init(
        pixelScale: Double = 1,
        nativeScale: Double = 1,
        maximumFramesPerSecond: Int = 60,
        displayCount: Int = 1,
        isReduceMotionEnabled: Bool = false,
        screenPixelSize: MetalPoint = MetalPoint(x: 0, y: 0),
        screenPointSize: MetalPoint = MetalPoint(x: 0, y: 0)
    ) {
        self.pixelScale = pixelScale
        self.nativeScale = nativeScale
        self.maximumFramesPerSecond = maximumFramesPerSecond
        self.displayCount = displayCount
        self.isReduceMotionEnabled = isReduceMotionEnabled
        self.screenPixelSize = screenPixelSize
        self.screenPointSize = screenPointSize
    }
}
