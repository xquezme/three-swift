import ThreeMacros

/// A subgroup or warp intrinsic.
@ThreeCaseNames
public enum SubgroupMethod: String, Sendable, Hashable, CaseIterable {
    case subgroupElect
    case subgroupBallot
    case subgroupAdd
    case subgroupInclusiveAdd
    case subgroupExclusiveAdd
    case subgroupMul
    case subgroupInclusiveMul
    case subgroupExclusiveMul
    case subgroupAnd
    case subgroupOr
    case subgroupXor
    case subgroupMin
    case subgroupMax
    case subgroupAll
    case subgroupAny
    case subgroupBroadcastFirst
    case subgroupBroadcast
    case subgroupShuffle
    case subgroupShuffleXor
    case subgroupShuffleUp
    case subgroupShuffleDown
}
