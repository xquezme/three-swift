---
title: "TSWMarchingCubes"
sidebar_label: "TSWMarchingCubes"
description: "Public class TSWMarchingCubes in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMarchingCubes: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithResolution:material:) public init(resolution: Int, material: TSWMaterial)
```

## Properties

### isMarchingCubes

```swift title="Declaration"
@objc public var isMarchingCubes: Bool
```

### isolation

```swift title="Declaration"
@objc public var isolation: Float
```

### enableUvs

```swift title="Declaration"
@objc public var enableUvs: Bool
```

### enableColors

```swift title="Declaration"
@objc public var enableColors: Bool
```

## Methods

### initField

```swift title="Declaration"
@objc(initFieldWithResolution:) public func initField(_ resolution: Int)
```

### addBall

```swift title="Declaration"
@objc(addBallX:y:z:strength:subtract:color:) public func addBall(
    ballx: Float,
    bally: Float,
    ballz: Float,
    strength: Float,
    subtract: Float,
    color: TSWColor?,
)
```

### addPlaneX

```swift title="Declaration"
@objc(addPlaneXWithStrength:subtract:) public func addPlaneX(strength: Float, subtract: Float)
```

### addPlaneY

```swift title="Declaration"
@objc(addPlaneYWithStrength:subtract:) public func addPlaneY(strength: Float, subtract: Float)
```

### addPlaneZ

```swift title="Declaration"
@objc(addPlaneZWithStrength:subtract:) public func addPlaneZ(strength: Float, subtract: Float)
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### update

```swift title="Declaration"
@objc public func update()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWMarchingCubes.swift` and module `ThreeSwift`.

