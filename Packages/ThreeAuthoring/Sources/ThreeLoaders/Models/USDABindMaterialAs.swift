import ThreeMacros

/// The binding strength of a USD material relationship.
@ThreeCaseNames
public enum USDABindMaterialAs: String, Sendable, Hashable, CaseIterable {
    /// A binding on a descendant prim overrides this binding.
    case weakerThanDescendants = "weakerThanDescendants"
    /// This binding overrides bindings on descendant prims.
    case strongerThanDescendants = "strongerThanDescendants"
}
