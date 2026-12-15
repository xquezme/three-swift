---
title: "TSWMetalArgumentBuffer"
sidebar_label: "TSWMetalArgumentBuffer"
description: "Public class TSWMetalArgumentBuffer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalArgumentBuffer: NSObject
```

## Properties

### encodedLength

```swift title="Declaration"
@objc public var encodedLength: Int
```

### alignment

```swift title="Declaration"
@objc public var alignment: Int
```

### bufferIndex

```swift title="Declaration"
@objc public var bufferIndex: Int
```

### buffer

```swift title="Declaration"
@objc public var buffer: any MTLBuffer
```

## Methods

### setBuffer

```swift title="Declaration"
public func setBuffer(_ buffer: (any MTLBuffer)?, offset: Int, index: Int)
```

### setTexture

```swift title="Declaration"
public func setTexture(_ texture: (any MTLTexture)?, index: Int)
```

### setSamplerState

```swift title="Declaration"
public func setSamplerState(_ sampler: (any MTLSamplerState)?, index: Int)
```

### setRenderPipelineState

```swift title="Declaration"
public func setRenderPipelineState(_ pipelineState: (any MTLRenderPipelineState)?, index: Int)
```

### setBytes

```swift title="Declaration"
public func setBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int)
```

### setArgumentBuffer

```swift title="Declaration"
public func setArgumentBuffer(_ argumentBuffer: TSWMetalArgumentBuffer?, offset: Int, index: Int)
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWMetalFeatureFacades.swift` and module `ThreeSwift`.

