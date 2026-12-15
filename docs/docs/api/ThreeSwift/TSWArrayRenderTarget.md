---
title: "TSWArrayRenderTarget"
sidebar_label: "TSWArrayRenderTarget"
description: "Public class TSWArrayRenderTarget in ThreeSwift."
---

```swift title="Declaration"
public final class TSWArrayRenderTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(width: Int, height: Int, depth: Int)
```

## Properties

### isArrayRenderTarget

```swift title="Declaration"
@objc public var isArrayRenderTarget: Bool
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### depth

```swift title="Declaration"
@objc public var depth: Int
```

### depthBuffer

```swift title="Declaration"
@objc public var depthBuffer: Bool
```

### stencilBuffer

```swift title="Declaration"
@objc public var stencilBuffer: Bool
```

### texture

```swift title="Declaration"
@objc public var texture: TSWRenderTargetTexture
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

### setSize (2)

```swift title="Declaration"
public func setSize(width: Int, height: Int, depth: Int)
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWArrayRenderTarget
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWArrayRenderTarget) -> TSWArrayRenderTarget
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/ObjC/TSWCoreFacades.swift` and module `ThreeSwift`.

