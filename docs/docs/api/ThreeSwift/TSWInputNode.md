---
title: "TSWInputNode"
sidebar_label: "TSWInputNode"
description: "Public class TSWInputNode in ThreeSwift."
---

```swift title="Declaration"
public class TSWInputNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public convenience init(value: Any)
```

### init (2)

```swift title="Declaration"
public init(value: Any, nodeType: String?)
```

## Properties

### value

```swift title="Declaration"
@objc public var value: Any
```

### precision

```swift title="Declaration"
@objc public var precision: String?
```

## Methods

### setPrecision

```swift title="Declaration"
@objc(setPrecisionValue:) public func setPrecision(_ precision: String?) -> TSWInputNode
```

### getInputType

```swift title="Declaration"
@objc(getInputTypeWithBuilder:) public func getInputType(_ builder: TSWNodeBuilder) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades2.swift` and module `ThreeSwift`.

