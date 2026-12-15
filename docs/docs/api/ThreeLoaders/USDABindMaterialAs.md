---
title: "USDABindMaterialAs"
sidebar_label: "USDABindMaterialAs"
description: "The binding strength of a USD material relationship."
---

```swift title="Declaration"
public enum USDABindMaterialAs: String, Sendable, Hashable, CaseIterable
```

The binding strength of a USD material relationship.

## Enumeration Cases

### weakerThanDescendants

```swift title="Declaration"
case weakerThanDescendants = "weakerThanDescendants"
/// This binding overrides bindings on descendant prims.
```

A binding on a descendant prim overrides this binding.

### strongerThanDescendants

```swift title="Declaration"
case strongerThanDescendants = "strongerThanDescendants"
}
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Models/USDABindMaterialAs.swift` and module `ThreeLoaders`.

