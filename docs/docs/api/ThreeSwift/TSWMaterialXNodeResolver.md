---
title: "TSWMaterialXNodeResolver"
sidebar_label: "TSWMaterialXNodeResolver"
description: "Public class TSWMaterialXNodeResolver in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMaterialXNodeResolver: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @Sendable (TSWMaterialXNode, String?) -> TSWNode?)
```

## Methods

### resolve

```swift title="Declaration"
@objc(resolveNode:out:) public func resolve(_ node: TSWMaterialXNode, out: String?) -> TSWNode?
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades2.swift` and module `ThreeSwift`.

