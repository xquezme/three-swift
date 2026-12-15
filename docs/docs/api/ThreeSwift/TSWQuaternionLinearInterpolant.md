---
title: "TSWQuaternionLinearInterpolant"
sidebar_label: "TSWQuaternionLinearInterpolant"
description: "Public class TSWQuaternionLinearInterpolant in ThreeSwift."
---

```swift title="Declaration"
public final class TSWQuaternionLinearInterpolant: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithParameterPositions:sampleValues:sampleSize:) public init(
    parameterPositions: [Float],
    sampleValues: [Float],
    sampleSize: Int,
)
```

## Properties

### parameterPositions

```swift title="Declaration"
@objc public var parameterPositions: [Float]
```

### sampleValues

```swift title="Declaration"
@objc public var sampleValues: [Float]
```

### valueSize

```swift title="Declaration"
@objc public var valueSize: Int
```

## Methods

### evaluate

```swift title="Declaration"
@objc(evaluate:) public func evaluate(_ t: Float) -> [NSNumber]
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/ObjC/TSWInterpolantsAndCore.swift` and module `ThreeSwift`.

