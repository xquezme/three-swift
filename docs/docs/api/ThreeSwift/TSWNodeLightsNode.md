---
title: "TSWNodeLightsNode"
sidebar_label: "TSWNodeLightsNode"
description: "Public class TSWNodeLightsNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeLightsNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### lights

```swift title="Declaration"
@objc public var lights: [TSWNodeLightInfo]
```

### shadowNodes

```swift title="Declaration"
@objc public var shadowNodes: [TSWNodeShadowNode]
```

### ambientColorUniform

```swift title="Declaration"
@objc public var ambientColorUniform: TSWUniformNode
```

### uniformNodes

```swift title="Declaration"
@objc public var uniformNodes: [TSWUniformNode]
```

### ambientLights

```swift title="Declaration"
@objc public var ambientLights: [TSWNodeLightInfo]
```

### directionalLights

```swift title="Declaration"
@objc public var directionalLights: [TSWNodeLightInfo]
```

### pointLights

```swift title="Declaration"
@objc public var pointLights: [TSWNodeLightInfo]
```

### spotLights

```swift title="Declaration"
@objc public var spotLights: [TSWNodeLightInfo]
```

### hemisphereLights

```swift title="Declaration"
@objc public var hemisphereLights: [TSWNodeLightInfo]
```

## Methods

### setLights

```swift title="Declaration"
public func setLights(_ lights: [TSWObject3D])
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

