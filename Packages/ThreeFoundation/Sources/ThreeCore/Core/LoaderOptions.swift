import ThreeMacros

/// The cross-origin credentials mode for loader requests.
@ThreeCaseNames
public enum LoaderCrossOrigin: String, Sendable, CaseIterable {
    /// Send the request without credentials.
    case anonymous
    /// Send credentials with the request.
    case useCredentials = "use-credentials"
}

/// The request priority hint for a loader.
@ThreeCaseNames
public enum RequestPriority: String, Sendable, CaseIterable {
    /// Mark the request as high priority.
    case high
    /// Mark the request as low priority.
    case low
    /// Let the system select the priority.
    case auto
}

/// The HTTP cache mode for loader requests.
@ThreeCaseNames
public enum RequestCache: String, Sendable, CaseIterable {
    /// Use the default protocol cache policy.
    case `default`
    /// Bypass the cache for the request.
    case noStore = "no-store"
    /// Reload the resource from the source.
    case reload
    /// Validate cached data with the source.
    case noCache = "no-cache"
    /// Prefer cached data when present.
    case forceCache = "force-cache"
    /// Use only cached data.
    case onlyIfCached = "only-if-cached"
}

/// The packing method stored on a packed buffer attribute.
@ThreeCaseNames
public enum AttributePackingMethod: String, Sendable, CaseIterable {
    /// Use the default byte encoding.
    case `default` = "DEFAULT"
    /// Use one-byte octahedral normal encoding.
    case oct1Byte = "OCT1Byte"
    /// Use two-byte octahedral normal encoding.
    case oct2Byte = "OCT2Byte"
    /// Use angle-based normal encoding.
    case angles = "ANGLES"
}
