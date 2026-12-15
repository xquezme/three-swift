import ThreeMacros

/// The buffer that the next bitonic sort step reads.
@ThreeCaseNames
public enum GPGPUBufferSlot: String, Sendable, Hashable, CaseIterable {
    /// The main data buffer.
    case data = "Data"
    /// The temporary buffer.
    case temp = "Temp"
}
