---
title: "LoaderCrossOrigin"
sidebar_label: "LoaderCrossOrigin"
description: "The cross-origin credentials mode for loader requests."
---

```swift title="Declaration"
public enum LoaderCrossOrigin: String, Sendable, CaseIterable
```

The cross-origin credentials mode for loader requests.

## Enumeration Cases

### anonymous

```swift title="Declaration"
case anonymous
```

Send the request without credentials.

### useCredentials

```swift title="Declaration"
case useCredentials = "use-credentials"
}
```

Send credentials with the request.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/LoaderOptions.swift` and module `ThreeCore`.

