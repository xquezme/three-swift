---
title: "TSWParameters"
sidebar_label: "TSWParameters"
description: "Public class TSWParameters in ThreeSwift."
---

```swift title="Declaration"
public class TSWParameters: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWParametersOptions)
```

## Properties

### paramList

```swift title="Declaration"
@objc public var paramList: TSWList
```

### groups

```swift title="Declaration"
@objc public var groups: [TSWParametersGroup]
```

## Methods

### createGroup

```swift title="Declaration"
@objc(createGroup:) public func createGroup(_ name: String) -> TSWParametersGroup
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades3.swift` and module `ThreeSwift`.

