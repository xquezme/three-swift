---
title: "TSWBufferAttributeSnapshot"
sidebar_label: "TSWBufferAttributeSnapshot"
description: "Public class TSWBufferAttributeSnapshot in ThreeSwift."
---

```swift title="Declaration"
public final class TSWBufferAttributeSnapshot: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(attribute: TSWBufferAttribute)
```

### init (2)

```swift title="Declaration"
public init(
    name: String,
    array: TSWTypedArray,
    itemSize: Int,
    count: Int,
    normalized: Bool,
    isPacked: Bool,
    packingMethod: TSWAttributePackingMethod?,
    bytes: NSNumber?,
    usage: TSWUsage,
    gpuType: TSWTextureDataType,
    version: Int,
)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### array

```swift title="Declaration"
@objc public var array: TSWTypedArray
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

### hasBytes

```swift title="Declaration"
@objc public var hasBytes: Bool
```

### usage

```swift title="Declaration"
@objc public var usage: TSWUsage
```

### gpuType

```swift title="Declaration"
@objc public var gpuType: TSWTextureDataType
```

### version

```swift title="Declaration"
@objc public var version: Int
```

## Methods

### copy

```swift title="Declaration"
@objc(copySnapshot) public func copy() -> TSWBufferAttributeSnapshot
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWSnapshotFacades.swift` and module `ThreeSwift`.

