---
title: "TSWMetalResidencySet"
sidebar_label: "TSWMetalResidencySet"
description: "Public class TSWMetalResidencySet in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalResidencySet: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(device: (any MTLDevice)?, label: String?, initialCapacity: Int) throws
```

## Properties

### device

```swift title="Declaration"
@objc public var device: any MTLDevice
```

### residencySet

```swift title="Declaration"
@objc public var residencySet: any MTLResidencySet
```

### label

```swift title="Declaration"
@objc public var label: String?
```

### allocatedSize

```swift title="Declaration"
@objc public var allocatedSize: Int
```

### allocationCount

```swift title="Declaration"
@objc public var allocationCount: Int
```

## Methods

### add

```swift title="Declaration"
public func add(_ allocation: any MTLAllocation)
```

### add (2)

```swift title="Declaration"
public func add(_ buffer: any MTLBuffer)
```

### add (3)

```swift title="Declaration"
public func add(_ texture: any MTLTexture)
```

### add (4)

```swift title="Declaration"
public func add(_ heap: any MTLHeap)
```

### remove

```swift title="Declaration"
public func remove(_ allocation: any MTLAllocation)
```

### removeAll

```swift title="Declaration"
@objc public func removeAll()
```

### contains

```swift title="Declaration"
public func contains(_ allocation: any MTLAllocation) -> Bool
```

### commit

```swift title="Declaration"
@objc public func commit()
```

### requestResidency

```swift title="Declaration"
@objc public func requestResidency()
```

### endResidency

```swift title="Declaration"
@objc public func endResidency()
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWMetalFeatureFacades.swift` and module `ThreeSwift`.

