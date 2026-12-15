---
title: "TSWXRControllerModelLoader"
sidebar_label: "TSWXRControllerModelLoader"
description: "Public class TSWXRControllerModelLoader in ThreeSwift."
---

```swift title="Declaration"
public final class TSWXRControllerModelLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping (String, @escaping (TSWObject3D?, NSError?) -> Void) -> Void)
```

## Methods

### loadModel

```swift title="Declaration"
public func loadModel(at path: String, completion: @escaping (TSWObject3D?, NSError?) -> Void)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

