---
title: "TSWGeometryAttribute"
sidebar_label: "TSWGeometryAttribute"
description: "Public class TSWGeometryAttribute in ThreeSwift."
---

```swift title="Declaration"
public final class TSWGeometryAttribute: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(bufferAttribute: TSWBufferAttribute)
```

### init (2)

```swift title="Declaration"
public convenience init(interleavedBufferAttribute: TSWInterleavedBufferAttribute)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### itemSize

```swift title="Declaration"
@objc public var itemSize: Int
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### normalized

```swift title="Declaration"
@objc public var normalized: Bool
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

### arrayLength

```swift title="Declaration"
@objc public var arrayLength: Int
```

### arrayKind

```swift title="Declaration"
@objc public var arrayKind: String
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

### getW

```swift title="Declaration"
@objc(getW:) public func getW(_ index: Int) -> Float
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWBufferAttribute
```

### toJSON

```swift title="Declaration"
@objc public func toJSON() -> [String: Any]
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/ObjC/TSWGeometryFacades.swift` and module `ThreeSwift`.

