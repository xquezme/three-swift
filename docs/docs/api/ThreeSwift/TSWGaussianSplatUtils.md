---
title: "TSWGaussianSplatUtils"
sidebar_label: "TSWGaussianSplatUtils"
description: "Public class TSWGaussianSplatUtils in ThreeSwift."
---

```swift title="Declaration"
public final class TSWGaussianSplatUtils: NSObject
```

## Properties

### shC0

```swift title="Declaration"
@objc public static var shC0: Float
```

### shBandComponents

```swift title="Declaration"
@objc public static var shBandComponents: [Int]
```

### shBandWords

```swift title="Declaration"
@objc public static var shBandWords: [Int]
```

## Methods

### sigmoid

```swift title="Declaration"
@objc public static func sigmoid(_ value: Float) -> Float
```

### sh0ToLinear

```swift title="Declaration"
@objc public static func sh0ToLinear(_ coefficient: Float) -> Float
```

### linearToSH0

```swift title="Declaration"
@objc public static func linearToSH0(_ color: Float) -> Float
```

### writeColorBytes

```swift title="Declaration"
public static func writeColorBytes(
    _ target: [Float],
    offset: Int,
    r: Float,
    g: Float,
    b: Float,
    a: Float,
) -> [Float]
```

### writeColorBytesFromSH0

```swift title="Declaration"
public static func writeColorBytesFromSH0(
    _ target: [Float],
    offset: Int,
    r: Float,
    g: Float,
    b: Float,
    a: Float,
) -> [Float]
```

### writeCovariance

```swift title="Declaration"
public static func writeCovariance(
    _ target: [Float],
    offset: Int,
    sx: Float,
    sy: Float,
    sz: Float,
    qx: Float,
    qy: Float,
    qz: Float,
    qw: Float,
) -> [Float]
```

### createPackedSphericalHarmonicsBand

```swift title="Declaration"
public static func createPackedSphericalHarmonicsBand(
    _ count: Int,
    _ degree: Int,
) -> TSWPackedSphericalHarmonicsBand
```

### createSphericalHarmonicsAttribute

```swift title="Declaration"
public static func createSphericalHarmonicsAttribute(
    _ values: [UInt32],
    count: Int,
    degree: Int,
) throws -> TSWBufferAttribute
```

### getSphericalHarmonicsDegree

```swift title="Declaration"
public static func getSphericalHarmonicsDegree(_ geometry: TSWBufferGeometry?) throws -> NSNumber
```

### createGaussianSplatGeometry

```swift title="Declaration"
public static func createGaussianSplatGeometry(
    centers: [Float],
    covariances: [Float],
    colors: [Float],
    sphericalHarmonics: [String: Any],
) throws -> TSWBufferGeometry
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades.swift` and module `ThreeSwift`.

