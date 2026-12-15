---
title: "GPGPUBufferSlot"
sidebar_label: "GPGPUBufferSlot"
description: "The buffer that the next bitonic sort step reads."
---

```swift title="Declaration"
public enum GPGPUBufferSlot: String, Sendable, Hashable, CaseIterable
```

The buffer that the next bitonic sort step reads.

## Enumeration Cases

### data

```swift title="Declaration"
case data = "Data"
/// The temporary buffer.
```

The main data buffer.

### temp

```swift title="Declaration"
case temp = "Temp"
}
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Core/GPGPUBufferSlot.swift` and module `ThreeLoaders`.

