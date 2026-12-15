---
title: "ComputeScope"
sidebar_label: "ComputeScope"
description: "An address space scope used by compute nodes."
---

```swift title="Declaration"
public enum ComputeScope: String, Sendable, Hashable, CaseIterable
```

An address space scope used by compute nodes.

## Enumeration Cases

### workgroup

```swift title="Declaration"
case workgroup
```

Workgroup shared memory.

### storage

```swift title="Declaration"
case storage
```

A storage buffer.

### texture

```swift title="Declaration"
case texture
```

A storage texture.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeScope.swift` and module `ThreeNodes`.

