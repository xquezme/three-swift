---
title: "TSWNodeOutputNode"
sidebar_label: "TSWNodeOutputNode"
description: "Public class TSWNodeOutputNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeOutputNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(
    node wrapped: TSWNode,
    toneMapping: TSWToneMapping,
    outputColorSpace: TSWColorSpace,
    exposure: Float,
)
```

### init (2)

```swift title="Declaration"
public convenience init(node wrapped: TSWNode, toneMapping: TSWToneMapping, outputColorSpace: TSWColorSpace)
```

## Properties

### node

```swift title="Declaration"
@objc public var node: TSWNode
```

### toneMapping

```swift title="Declaration"
@objc public var toneMapping: TSWToneMapping
```

### outputColorSpace

```swift title="Declaration"
@objc public var outputColorSpace: TSWColorSpace
```

### exposure

```swift title="Declaration"
@objc public var exposure: Float
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

