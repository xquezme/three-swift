---
title: "TSWMetalFrameMetricsRecorder"
sidebar_label: "TSWMetalFrameMetricsRecorder"
description: "Public class TSWMetalFrameMetricsRecorder in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalFrameMetricsRecorder: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(capacity: Int)
```

## Methods

### record

```swift title="Declaration"
@objc public func record(_ timestamp: Double)
```

### snapshot

```swift title="Declaration"
public func snapshot(completion: @escaping (TSWMetalFrameMetrics) -> Void)
```

### reset

```swift title="Declaration"
@objc public func reset()
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWRenderFacades.swift` and module `ThreeSwift`.

