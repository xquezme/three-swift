---
title: "AbortSignal"
sidebar_label: "AbortSignal"
description: "A cancellation signal for loader requests."
---

```swift title="Declaration"
public final class AbortSignal: Sendable
```

A cancellation signal for loader requests.

```js
const signal = controller.signal;
console.log( signal.aborted );
```

```swift
let signal = controller.signal
print(signal.aborted)
```

## Properties

### aborted

```swift title="Declaration"
public var aborted: Bool
```

Whether the signal has been aborted.

### isAborted

```swift title="Declaration"
public var isAborted: Bool
```

Alias for `aborted`.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/LoadingManager.swift` and module `ThreeCore`.

