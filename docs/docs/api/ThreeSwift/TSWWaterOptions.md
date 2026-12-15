---
title: "TSWWaterOptions"
sidebar_label: "TSWWaterOptions"
description: "Public class TSWWaterOptions in ThreeSwift."
---

```swift title="Declaration"
public final class TSWWaterOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### textureWidth

```swift title="Declaration"
@objc public var textureWidth: Int = 512
```

### textureHeight

```swift title="Declaration"
@objc public var textureHeight: Int = 512
```

### clipBias

```swift title="Declaration"
@objc public var clipBias: Float = 0
```

### alpha

```swift title="Declaration"
@objc public var alpha: Float = 1
```

### time

```swift title="Declaration"
@objc public var time: Float = 0
```

### sunDirection

```swift title="Declaration"
@objc public var sunDirection: TSWVector3 = TSWVector3(x: 0.70707, y: 0.70707, z: 0)
```

### sunColor

```swift title="Declaration"
@objc public var sunColor: TSWColor = TSWColor(hex: 0xffffff)
```

### waterColor

```swift title="Declaration"
@objc public var waterColor: TSWColor = TSWColor(hex: 0x7F7F7F)
```

### distortionScale

```swift title="Declaration"
@objc public var distortionScale: Float = 20
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWWater.swift` and module `ThreeSwift`.

