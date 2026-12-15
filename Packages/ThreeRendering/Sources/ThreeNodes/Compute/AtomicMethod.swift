import ThreeMacros

/// An atomic operation on a storage or workgroup buffer element.
@ThreeCaseNames
public enum AtomicMethod: String, Sendable, Hashable, CaseIterable {
    case atomicLoad
    case atomicStore
    case atomicAdd
    case atomicSub
    case atomicMax
    case atomicMin
    case atomicAnd
    case atomicOr
    case atomicXor
}
