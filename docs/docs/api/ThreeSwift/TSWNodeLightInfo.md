---
title: "TSWNodeLightInfo"
sidebar_label: "TSWNodeLightInfo"
description: "Public class TSWNodeLightInfo in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeLightInfo: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init?(object: TSWObject3D)
```

## Properties

### kind

```swift title="Declaration"
@objc public var kind: String
```

### object

```swift title="Declaration"
@objc public var object: TSWObject3D
```

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### color

```swift title="Declaration"
@objc public var color: TSWColor
```

### groundColor

```swift title="Declaration"
@objc public var groundColor: TSWColor
```

### intensity

```swift title="Declaration"
@objc public var intensity: Float
```

### position

```swift title="Declaration"
@objc public var position: TSWVector3
```

### direction

```swift title="Declaration"
@objc public var direction: TSWVector3
```

### distance

```swift title="Declaration"
@objc public var distance: Float
```

### decay

```swift title="Declaration"
@objc public var decay: Float
```

### angle

```swift title="Declaration"
@objc public var angle: Float
```

### penumbra

```swift title="Declaration"
@objc public var penumbra: Float
```

### castShadow

```swift title="Declaration"
@objc public var castShadow: Bool
```

### shadowNode

```swift title="Declaration"
@objc public var shadowNode: TSWNodeShadowNode?
```

## Methods

### refresh

```swift title="Declaration"
@objc public func refresh()
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

