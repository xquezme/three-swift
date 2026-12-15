---
title: "TSWMaterialXSurfaceApply"
sidebar_label: "TSWMaterialXSurfaceApply"
description: "Public class TSWMaterialXSurfaceApply in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMaterialXSurfaceApply: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    handler:
        @escaping (TSWNodeMaterial, [String: TSWNode], TSWMaterialXLog, String?, [String: TSWNode])
        ->
        Void
)
```

## Methods

### apply

```swift title="Declaration"
public func apply(
    _ material: TSWNodeMaterial,
    inputs: [String: TSWNode],
    log: TSWMaterialXLog,
    nodeName: String?,
    authored: [String: TSWNode],
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades2.swift` and module `ThreeSwift`.

