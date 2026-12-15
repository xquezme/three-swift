---
title: "TSWNodeBuilderContext"
sidebar_label: "TSWNodeBuilderContext"
description: "Public class TSWNodeBuilderContext in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeBuilderContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### getOutput

```swift title="Declaration"
@objc public var getOutput: ((TSWNode) -> TSWNode)?
```

### hasOutputCallback

```swift title="Declaration"
@objc public var hasOutputCallback: Bool
```

## Methods

### setOutputCallback

```swift title="Declaration"
public func setOutputCallback(_ callback: ((TSWNode) -> TSWNode)?)
```

### resolveOutput

```swift title="Declaration"
@objc(resolveOutput:) public func resolveOutput(_ node: TSWNode) -> TSWNode
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

