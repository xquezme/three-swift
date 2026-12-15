---
title: "RequestCache"
sidebar_label: "RequestCache"
description: "The HTTP cache mode for loader requests."
---

```swift title="Declaration"
public enum RequestCache: String, Sendable, CaseIterable
```

The HTTP cache mode for loader requests.

## Enumeration Cases

### default

```swift title="Declaration"
case `default`
```

Use the default protocol cache policy.

### noStore

```swift title="Declaration"
case noStore = "no-store"
/// Reload the resource from the source.
```

Bypass the cache for the request.

### reload

```swift title="Declaration"
case reload
```

### noCache

```swift title="Declaration"
case noCache = "no-cache"
/// Prefer cached data when present.
```

Validate cached data with the source.

### forceCache

```swift title="Declaration"
case forceCache = "force-cache"
/// Use only cached data.
```

### onlyIfCached

```swift title="Declaration"
case onlyIfCached = "only-if-cached"
}
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/LoaderOptions.swift` and module `ThreeCore`.

