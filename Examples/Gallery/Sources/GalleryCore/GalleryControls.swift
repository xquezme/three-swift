import CoreGraphics
import Foundation
import Observation

@MainActor
@Observable
public final class GalleryControls {
    public var orbitYaw: Float = 0
    public var orbitPitch: Float = 0
    public var zoom: Float = 1
    public var timeScale: Float = 1
    public var isPaused = false
    public var exposure: Float = 1
    public var autoRotate = true
    public var metalness: Float = 1.0
    public var roughness: Float = 0.0
    public var spotIntensity: Float = 100
    public var spotDistance: Float = 0
    public var spotAngle: Float = Float.pi / 6
    public var spotPenumbra: Float = 1
    public var spotDecay: Float = 2
    public var spotFocus: Float = 1
    public var spotShadowIntensity: Float = 1
    public var spotUseMap = true
    public var bloomThreshold: Float = 0.0
    public var bloomStrength: Float = 1.0
    public var bloomRadius: Float = 0.5
    public var showFrameMetrics = true
    public var frameMetricsText = ""
    public var captureActive = false
    public var rayTracingAvailable = false
    public var statusMessage = ""

    public init() {}

    public func resetCamera() {
        orbitYaw = 0
        orbitPitch = 0
        zoom = 1
    }
}
