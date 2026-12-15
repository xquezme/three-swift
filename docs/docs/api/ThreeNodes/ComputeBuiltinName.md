---
title: "ComputeBuiltinName"
sidebar_label: "ComputeBuiltinName"
description: "A compute-scope builtin value exposed by the current dispatch."
---

```swift title="Declaration"
public enum ComputeBuiltinName: String, Sendable, Hashable, CaseIterable
```

A compute-scope builtin value exposed by the current dispatch.

## Enumeration Cases

### localId

```swift title="Declaration"
case localId
```

### workgroupId

```swift title="Declaration"
case workgroupId
```

### globalId

```swift title="Declaration"
case globalId
```

### numWorkgroups

```swift title="Declaration"
case numWorkgroups
```

### subgroupSize

```swift title="Declaration"
case subgroupSize
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeBuiltinName.swift` and module `ThreeNodes`.

