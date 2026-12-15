---
title: "TSWMaterialXNodeDefs"
sidebar_label: "TSWMaterialXNodeDefs"
description: "Public class TSWMaterialXNodeDefs in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMaterialXNodeDefs: NSObject
```

## Methods

### nodeDefNames

```swift title="Declaration"
@objc(nodeDefNamesForCategory:) public static func nodeDefNames(for category: String) -> [String]
```

### resolveNodeDef

```swift title="Declaration"
@objc(resolveNodeDefForNode:type:documentNodeDefs:) public static func resolveNodeDef(
    _ node: TSWMaterialXXMLNode,
    type: String?,
    documentNodeDefs: [TSWMaterialXNodeDef],
) -> TSWMaterialXNodeDef?
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWMaterialXNodeDefs.swift` and module `ThreeSwift`.

