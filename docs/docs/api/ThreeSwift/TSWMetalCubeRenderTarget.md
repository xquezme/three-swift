---
title: "TSWMetalCubeRenderTarget"
sidebar_label: "TSWMetalCubeRenderTarget"
description: "Public class TSWMetalCubeRenderTarget in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalCubeRenderTarget: NSObject
```

## Properties

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### pixelFormat

```swift title="Declaration"
@objc public var pixelFormat: MTLPixelFormat
```

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

### mipLevelCount

```swift title="Declaration"
@objc public var mipLevelCount: Int
```

### isDisposed

```swift title="Declaration"
@objc public var isDisposed: Bool
```

## Methods

### readFaceRGBA

```swift title="Declaration"
public func readFaceRGBA(face: Int) throws -> [Float]
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWRenderFacades.swift` and module `ThreeSwift`.

