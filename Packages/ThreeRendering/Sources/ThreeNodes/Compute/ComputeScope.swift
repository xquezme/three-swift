import ThreeMacros

/// An address space scope used by compute nodes.
@ThreeCaseNames
public enum ComputeScope: String, Sendable, Hashable, CaseIterable {
    /// Workgroup shared memory.
    case workgroup
    /// A storage buffer.
    case storage
    /// A storage texture.
    case texture
}
