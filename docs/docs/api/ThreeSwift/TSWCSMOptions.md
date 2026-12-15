---
title: "TSWCSMOptions"
sidebar_label: "TSWCSMOptions"
description: "Public class TSWCSMOptions in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCSMOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCamera:parent:) public init(camera: TSWPerspectiveCamera, parent: TSWObject3D)
```

## Properties

### cascades

```swift title="Declaration"
@objc public var cascades: Int = 3
```

### maxFar

```swift title="Declaration"
@objc public var maxFar: Float = 100000
```

### mode

```swift title="Declaration"
@objc public var mode: TSWCSMMode = TSWCSMMode(value: .practical)
```

### shadowMapSize

```swift title="Declaration"
@objc public var shadowMapSize: Int = 2048
```

### shadowBias

```swift title="Declaration"
@objc public var shadowBias: Float = 0.000001
```

### lightDirection

```swift title="Declaration"
@objc public var lightDirection = TSWVector3()
```

### lightIntensity

```swift title="Declaration"
@objc public var lightIntensity: Float = 3
```

### lightNear

```swift title="Declaration"
@objc public var lightNear: Float = 1
```

### lightFar

```swift title="Declaration"
@objc public var lightFar: Float = 2000
```

### lightMargin

```swift title="Declaration"
@objc public var lightMargin: Float = 200
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWCSM.swift` and module `ThreeSwift`.

