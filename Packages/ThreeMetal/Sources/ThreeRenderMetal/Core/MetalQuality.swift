import Foundation

/// A thermal pressure level reported by the operating system.
public enum MetalThermalState: Sendable, Equatable, CaseIterable {
    /// The thermal state is nominal.
    case nominal
    /// The device is slightly warm.
    case fair
    /// The device is hot and should reduce optional work.
    case serious
    /// The device is critically hot and should reduce work further.
    case critical

    /// Maps a process thermal state to a Metal thermal state.
    init(_ state: ProcessInfo.ThermalState) {
        switch state {
        case .nominal:
            self = .nominal
        case .fair:
            self = .fair
        case .serious:
            self = .serious
        case .critical:
            self = .critical
        @unknown default:
            self = .fair
        }
    }
}

/// Optional quality controls for pacing shadow updates, environment refreshes, and upload bytes.
///
/// Every default preserves Three.js rendering behavior. Enable ``adaptsToDeviceConditions`` to
/// let the renderer reduce optional work when the device reports thermal pressure or low power
/// mode.
///
/// ```swift
/// var quality = MetalQualitySettings()
/// quality.adaptsToDeviceConditions = true
/// renderer.qualitySettings = quality
/// ```
public struct MetalQualitySettings: Sendable, Equatable {
    /// Render shadow maps at most once per interval in frames. One updates every frame.
    public var shadowUpdateInterval: Int = 1

    /// Regenerate environment PMREM maps at most once per interval in frames. One updates every frame.
    public var environmentRefreshInterval: Int = 1

    /// Maximum geometry and texture upload bytes per frame. Zero removes the limit.
    public var uploadBudgetBytes: Int = 0

    /// Whether thermal pressure and low power mode can reduce optional work.
    public var adaptsToDeviceConditions: Bool = false

    /// Creates default quality settings that preserve normal rendering.
    public init() {}

    /// Creates quality settings with explicit values.
    public init(
        shadowUpdateInterval: Int = 1,
        environmentRefreshInterval: Int = 1,
        uploadBudgetBytes: Int = 0,
        adaptsToDeviceConditions: Bool = false,
    ) {
        self.shadowUpdateInterval = shadowUpdateInterval
        self.environmentRefreshInterval = environmentRefreshInterval
        self.uploadBudgetBytes = uploadBudgetBytes
        self.adaptsToDeviceConditions = adaptsToDeviceConditions
    }

    /// A copy with values clamped to valid ranges.
    var normalized: MetalQualitySettings {
        var copy = self
        copy.shadowUpdateInterval = Swift.max(1, shadowUpdateInterval)
        copy.environmentRefreshInterval = Swift.max(1, environmentRefreshInterval)
        copy.uploadBudgetBytes = Swift.max(0, uploadBudgetBytes)
        return copy
    }

    /// Returns the effective settings for a thermal state and low power mode.
    func effective(thermalState: MetalThermalState, lowPowerMode: Bool) -> MetalQualitySettings {
        let base = normalized
        guard base.adaptsToDeviceConditions else { return base }
        let degradedByThermal = thermalState == .serious || thermalState == .critical
        guard degradedByThermal || lowPowerMode else { return base }
        var result = base
        let severe = thermalState == .critical
        result.shadowUpdateInterval = Swift.max(base.shadowUpdateInterval, severe ? 4 : 2)
        result.environmentRefreshInterval = Swift.max(base.environmentRefreshInterval, severe ? 4 : 2)
        let baselineBudget = base.uploadBudgetBytes == 0 ? 4 * 1024 * 1024 : base.uploadBudgetBytes
        result.uploadBudgetBytes =
            severe
            ? Swift.max(512 * 1024, baselineBudget / 4)
            : Swift.max(1024 * 1024, baselineBudget / 2)
        return result
    }
}
