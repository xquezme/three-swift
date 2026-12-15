---
title: "TSWFunctionCallNode"
sidebar_label: "TSWFunctionCallNode"
description: "Public class TSWFunctionCallNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWFunctionCallNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(functionNode: TSWFunctionNode, arguments: [TSWNode], parameters: [String: TSWNode])
```

### init (2)

```swift title="Declaration"
public convenience init(functionNode: TSWFunctionNode, arguments: [TSWNode])
```

## Properties

### functionNode

```swift title="Declaration"
@objc public var functionNode: TSWFunctionNode
```

### arguments

```swift title="Declaration"
@objc public var arguments: [TSWNode]
```

### parameters

```swift title="Declaration"
@objc public var parameters: [String: TSWNode]
```

## Methods

### setParameters

```swift title="Declaration"
@objc(setCallParameters:) public func setParameters(_ parameters: [String: TSWNode]) -> TSWFunctionCallNode
```

### getParameters

```swift title="Declaration"
@objc public func getParameters() -> [String: TSWNode]
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades2.swift` and module `ThreeSwift`.

