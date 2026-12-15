---
title: "TSWNodeSceneContext"
sidebar_label: "TSWNodeSceneContext"
description: "Public class TSWNodeSceneContext in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeSceneContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(scene: TSWObject3D, renderer: TSWNodeRenderer?)
```

### init (2)

```swift title="Declaration"
public convenience init(scene: TSWObject3D)
```

## Properties

### scene

```swift title="Declaration"
@objc public var scene: TSWObject3D
```

### renderer

```swift title="Declaration"
@objc public var renderer: TSWNodeRenderer?
```

### lightsNode

```swift title="Declaration"
@objc public var lightsNode: TSWNodeLightsNode
```

### fogNode

```swift title="Declaration"
@objc public var fogNode: TSWNodeFogNode?
```

### environmentNode

```swift title="Declaration"
@objc public var environmentNode: TSWNodeEnvironmentNode?
```

### prevFog

```swift title="Declaration"
@objc public var prevFog: Any?
```

### prevEnvironment

```swift title="Declaration"
@objc public var prevEnvironment: TSWTexture?
```

## Methods

### getCacheKey

```swift title="Declaration"
@objc public func getCacheKey() -> Int
```

### update

```swift title="Declaration"
@objc public func update()
```

### getFogNode

```swift title="Declaration"
@objc public func getFogNode() -> TSWNodeFogNode?
```

### getEnvironmentNode

```swift title="Declaration"
@objc public func getEnvironmentNode() -> TSWNodeEnvironmentNode?
```

### refreshLightsFromScene

```swift title="Declaration"
@objc public func refreshLightsFromScene()
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

