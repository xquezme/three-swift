import ThreeMacros

/// A compute-scope builtin value exposed by the current dispatch.
@ThreeCaseNames
public enum ComputeBuiltinName: String, Sendable, Hashable, CaseIterable {
    case localId
    case workgroupId
    case globalId
    case numWorkgroups
    case subgroupSize
}
