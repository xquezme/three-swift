---
title: "TSWBufferAttribute"
sidebar_label: "TSWBufferAttribute"
description: "Public class TSWBufferAttribute in ThreeSwift."
---

```swift title="Declaration"
public class TSWBufferAttribute: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(values: [Float], itemSize: Int, normalized: Bool)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### itemSize

```swift title="Declaration"
@objc public var itemSize: Int
```

### normalized

```swift title="Declaration"
@objc public var normalized: Bool
```

### isPacked

```swift title="Declaration"
@objc public var isPacked: Bool
```

### packingMethod

```swift title="Declaration"
@objc public var packingMethod: TSWAttributePackingMethod?
```

### bytes

```swift title="Declaration"
@objc public var bytes: Int
```

## Methods

### getX

```swift title="Declaration"
@objc(getX:) public func getX(_ index: Int) -> Float
```

### getY

```swift title="Declaration"
@objc(getY:) public func getY(_ index: Int) -> Float
```

### getZ

```swift title="Declaration"
@objc(getZ:) public func getZ(_ index: Int) -> Float
```

### setX

```swift title="Declaration"
@objc(setX:atIndex:) public func setX(_ value: Float, at index: Int)
```

### setY

```swift title="Declaration"
@objc(setY:atIndex:) public func setY(_ value: Float, at index: Int)
```

### setZ

```swift title="Declaration"
@objc(setZ:atIndex:) public func setZ(_ value: Float, at index: Int)
```

### snapshot

```swift title="Declaration"
@objc public func snapshot() -> TSWBufferAttributeSnapshot
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWExtras2.swift` and module `ThreeSwift`.

