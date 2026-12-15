---
title: "TSWNURBSUtils"
sidebar_label: "TSWNURBSUtils"
description: "Public class TSWNURBSUtils in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNURBSUtils: NSObject
```

## Methods

### findSpan

```swift title="Declaration"
public static func findSpan(_ p: Int, _ u: Float, _ U: [Float]) -> Int
```

### calcBasisFunctions

```swift title="Declaration"
public static func calcBasisFunctions(_ span: Int, _ u: Float, _ p: Int, _ U: [Float]) -> [Float]
```

### calcBSplinePoint

```swift title="Declaration"
public static func calcBSplinePoint(
    _ p: Int,
    _ U: [Float],
    _ P: [TSWVector4],
    _ u: Float,
) -> TSWVector4
```

### calcBasisFunctionDerivatives

```swift title="Declaration"
public static func calcBasisFunctionDerivatives(
    _ span: Int,
    _ u: Float,
    _ p: Int,
    _ n: Int,
    _ U: [Float],
) -> [[Float]]
```

### calcBSplineDerivatives

```swift title="Declaration"
public static func calcBSplineDerivatives(
    _ p: Int,
    _ U: [Float],
    _ P: [TSWVector4],
    _ u: Float,
    _ nd: Int,
) -> [TSWVector4]
```

### calcKoverI

```swift title="Declaration"
public static func calcKoverI(_ k: Int, _ i: Int) -> Float
```

### calcRationalCurveDerivatives

```swift title="Declaration"
public static func calcRationalCurveDerivatives(_ Pders: [TSWVector4]) -> [TSWVector3]
```

### calcNURBSDerivatives

```swift title="Declaration"
public static func calcNURBSDerivatives(
    _ p: Int,
    _ U: [Float],
    _ P: [TSWVector4],
    _ u: Float,
    _ nd: Int,
) -> [TSWVector3]
```

### calcSurfacePoint

```swift title="Declaration"
public static func calcSurfacePoint(
    _ p: Int,
    _ q: Int,
    _ U: [Float],
    _ V: [Float],
    _ P: [[TSWVector4]],
    _ u: Float,
    _ v: Float,
    _ target: TSWVector3,
) -> TSWVector3
```

### calcVolumePoint

```swift title="Declaration"
public static func calcVolumePoint(
    _ p: Int,
    _ q: Int,
    _ r: Int,
    _ U: [Float],
    _ V: [Float],
    _ W: [Float],
    _ P: [[[TSWVector4]]],
    _ u: Float,
    _ v: Float,
    _ w: Float,
    _ target: TSWVector3,
) -> TSWVector3
```

Defined in `Packages/ThreeRendering/Sources/ThreeCurves/ObjC/TSWCurveFacades.swift` and module `ThreeSwift`.

