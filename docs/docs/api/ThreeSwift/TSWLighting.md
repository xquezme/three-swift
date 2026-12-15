---
title: "TSWLighting"
sidebar_label: "TSWLighting"
description: "Public class TSWLighting in ThreeSwift."
---

```swift title="Declaration"
public class TSWLighting: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### createNode

```swift title="Declaration"
@objc(createNodeWithLights:) public func createNode(_ lights: [TSWObject3D]) -> TSWLightingNode
```

### beginRender

```swift title="Declaration"
@objc public func beginRender(_ scene: TSWObject3D)
```

### finishRender

```swift title="Declaration"
@objc public func finishRender(_ scene: TSWObject3D)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWLightingStrategies.swift` and module `ThreeSwift`.

