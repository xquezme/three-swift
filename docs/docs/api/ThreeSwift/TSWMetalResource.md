---
title: "TSWMetalResource"
sidebar_label: "TSWMetalResource"
description: "Public class TSWMetalResource in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalResource: NSObject
```

## Properties

### metalResource

```swift title="Declaration"
@objc public var metalResource: any MTLResource
```

### allocatedSize

```swift title="Declaration"
@objc public var allocatedSize: Int
```

### storageMode

```swift title="Declaration"
@objc public var storageMode: MTLStorageMode
```

### cpuCacheMode

```swift title="Declaration"
@objc public var cpuCacheMode: MTLCPUCacheMode
```

### hazardTrackingMode

```swift title="Declaration"
@objc public var hazardTrackingMode: MTLHazardTrackingMode
```

### heap

```swift title="Declaration"
@objc public var heap: (any MTLHeap)?
```

## Methods

### setPurgeableState

```swift title="Declaration"
public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWMetalFeatureFacades.swift` and module `ThreeSwift`.

