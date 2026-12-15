---
title: "TSWNodePMREMNode"
sidebar_label: "TSWNodePMREMNode"
description: "Public class TSWNodePMREMNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodePMREMNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(texture: TSWTexture, environmentTexture: TSWTexture?)
```

### init (2)

```swift title="Declaration"
public convenience init(texture: TSWTexture)
```

## Properties

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

### environmentTexture

```swift title="Declaration"
@objc public var environmentTexture: TSWTexture?
```

### usesRendererPMREM

```swift title="Declaration"
@objc public var usesRendererPMREM: Bool
```

## Methods

### connectRendererGeneratorIfNeeded

```swift title="Declaration"
@objc public func connectRendererGeneratorIfNeeded() -> Bool
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

