---
title: "TSWInterpolations"
sidebar_label: "TSWInterpolations"
description: "Public class TSWInterpolations in ThreeSwift."
---

```swift title="Declaration"
public final class TSWInterpolations: NSObject
```

## Methods

### catmullRom

```swift title="Declaration"
public static func catmullRom(
    _ t: Float,
    _ p0: Float,
    _ p1: Float,
    _ p2: Float,
    _ p3: Float,
) -> Float
```

### quadraticBezier

```swift title="Declaration"
public static func quadraticBezier(
    _ t: Float,
    _ p0: Float,
    _ p1: Float,
    _ p2: Float,
) -> Float
```

### cubicBezier

```swift title="Declaration"
public static func cubicBezier(
    _ t: Float,
    _ p0: Float,
    _ p1: Float,
    _ p2: Float,
    _ p3: Float,
) -> Float
```

Defined in `Packages/ThreeRendering/Sources/ThreeCurves/ObjC/TSWCurveFacades.swift` and module `ThreeSwift`.

