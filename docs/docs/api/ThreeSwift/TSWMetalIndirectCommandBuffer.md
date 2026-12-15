---
title: "TSWMetalIndirectCommandBuffer"
sidebar_label: "TSWMetalIndirectCommandBuffer"
description: "Public class TSWMetalIndirectCommandBuffer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalIndirectCommandBuffer: NSObject
```

## Properties

### commandCount

```swift title="Declaration"
@objc public var commandCount: Int
```

### bufferIndex

```swift title="Declaration"
@objc public var bufferIndex: Int
```

### indirectCommandBuffer

```swift title="Declaration"
@objc public var indirectCommandBuffer: any MTLIndirectCommandBuffer
```

## Methods

### reset

```swift title="Declaration"
@objc public func reset()
```

### reset (2)

```swift title="Declaration"
public func reset(range: NSRange)
```

### renderCommand

```swift title="Declaration"
public func renderCommand(at index: Int) -> TSWMetalIndirectRenderCommand
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWMetalFeatureFacades.swift` and module `ThreeSwift`.

