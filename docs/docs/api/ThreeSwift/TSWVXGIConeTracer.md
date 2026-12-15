---
title: "TSWVXGIConeTracer"
sidebar_label: "TSWVXGIConeTracer"
description: "Public class TSWVXGIConeTracer in ThreeSwift."
---

```swift title="Declaration"
public class TSWVXGIConeTracer: NSObject
```

## Properties

### volume

```swift title="Declaration"
@objc public var volume: TSWVXGIVolume
```

### maxSteps

```swift title="Declaration"
@objc public var maxSteps: Int
```

## Methods

### callAsFunction

```swift title="Declaration"
@objc(callAsFunction:direction:tanHalfAngle:maxDistance:aoDistance:) public func callAsFunction(
    _ origin: TSWVector3,
    _ direction: TSWVector3,
    _ tanHalfAngle: Float,
    _ maxDistance: Float,
    _ aoDistance: NSNumber?,
) -> TSWVXGIConeSample
```

### callAsFunction2

```swift title="Declaration"
@objc(callAsFunctionOrigin:direction:tanHalfAngle:maxDistance:aoDistance:) public func callAsFunction2(
    origin: TSWVector3,
    direction: TSWVector3,
    tanHalfAngle: Float,
    maxDistance: Float,
    aoDistance: NSNumber?,
) -> TSWVXGIConeSample
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades4.swift` and module `ThreeSwift`.

