---
title: "TSWInterpolant"
sidebar_label: "TSWInterpolant"
description: "Public class TSWInterpolant in ThreeSwift."
---

```swift title="Declaration"
public final class TSWInterpolant: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(parameterPositions: [Float], sampleValues: [Float], sampleSize: Int)
```

### init (3)

```swift title="Declaration"
public init(linearInterpolant: TSWLinearInterpolant)
```

### init (4)

```swift title="Declaration"
public init(cubicInterpolant: TSWCubicInterpolant)
```

### init (5)

```swift title="Declaration"
public init(discreteInterpolant: TSWDiscreteInterpolant)
```

### init (6)

```swift title="Declaration"
public init(quaternionLinearInterpolant: TSWQuaternionLinearInterpolant)
```

## Properties

### parameterPositions

```swift title="Declaration"
@objc public var parameterPositions: [Float]
```

### cachedIndex

```swift title="Declaration"
@objc public var cachedIndex: Int
```

### resultBuffer

```swift title="Declaration"
@objc public var resultBuffer: [Float]
```

### sampleValues

```swift title="Declaration"
@objc public var sampleValues: [Float]
```

### valueSize

```swift title="Declaration"
@objc public var valueSize: Int
```

### settings

```swift title="Declaration"
@objc public var settings: TSWInterpolantSettings?
```

### defaultSettings

```swift title="Declaration"
@objc public var defaultSettings: TSWInterpolantSettings
```

## Methods

### getSettings

```swift title="Declaration"
@objc public func getSettings() -> TSWInterpolantSettings
```

### evaluate

```swift title="Declaration"
public func evaluate(_ t: Float) -> [Float]
```

### copySampleValue

```swift title="Declaration"
public func copySampleValue(_ index: Int) -> [Float]
```

### interpolate

```swift title="Declaration"
public func interpolate(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
```

### intervalChanged

```swift title="Declaration"
public func intervalChanged(_ i1: Int, _ t0: Float, _ t1: Float)
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/ObjC/TSWMathFacades.swift` and module `ThreeSwift`.

