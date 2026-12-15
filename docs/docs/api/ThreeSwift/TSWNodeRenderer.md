---
title: "TSWNodeRenderer"
sidebar_label: "TSWNodeRenderer"
description: "Public class TSWNodeRenderer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeRenderer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(renderer: TSWRenderer)
```

## Properties

### toneMapping

```swift title="Declaration"
@objc public var toneMapping: TSWToneMapping
```

### outputColorSpace

```swift title="Declaration"
@objc public var outputColorSpace: TSWColorSpace
```

### toneMappingExposure

```swift title="Declaration"
@objc public var toneMappingExposure: Float
```

### supportsTextureCompare

```swift title="Declaration"
@objc public var supportsTextureCompare: Bool
```

### shadowMapEnabled

```swift title="Declaration"
@objc public var shadowMapEnabled: Bool
```

### cacheKey

```swift title="Declaration"
@objc public var cacheKey: String
```

## Methods

### beginRender

```swift title="Declaration"
@objc(beginRender:) public func beginRender(_ scene: TSWObject3D?)
```

### finishRender

```swift title="Declaration"
@objc(finishRender:) public func finishRender(_ scene: TSWObject3D?)
```

### advanceRenderFrame

```swift title="Declaration"
@objc public func advanceRenderFrame()
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

