---
title: "RequestPriority"
sidebar_label: "RequestPriority"
description: "The request priority hint for a loader."
---

```swift title="Declaration"
public enum RequestPriority: String, Sendable, CaseIterable
```

The request priority hint for a loader.

## Enumeration Cases

### high

```swift title="Declaration"
case high
```

Mark the request as high priority.

### low

```swift title="Declaration"
case low
```

Mark the request as low priority.

### auto

```swift title="Declaration"
case auto
```

Let the system select the priority.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/LoaderOptions.swift` and module `ThreeCore`.

