---
title: "TSWBufferAttributeReadable"
sidebar_label: "TSWBufferAttributeReadable"
description: "Public class TSWBufferAttributeReadable in ThreeSwift."
---

```swift title="Declaration"
public final class TSWBufferAttributeReadable: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(bufferAttribute: TSWBufferAttribute)
```

## Properties

### count

```swift title="Declaration"
@objc public var count: Int
```

## Methods

### getX

```swift title="Declaration"
@objc(getXAtIndex:) public func getX(_ index: Int) -> Float
```

### getY

```swift title="Declaration"
@objc(getYAtIndex:) public func getY(_ index: Int) -> Float
```

### getZ

```swift title="Declaration"
@objc(getZAtIndex:) public func getZ(_ index: Int) -> Float
```

### getW

```swift title="Declaration"
@objc(getWAtIndex:) public func getW(_ index: Int) -> Float
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/ObjC/TSWMathFacades.swift` and module `ThreeSwift`.

