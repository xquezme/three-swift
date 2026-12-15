---
title: "TSWBlurShaderUtils"
sidebar_label: "TSWBlurShaderUtils"
description: "Public class TSWBlurShaderUtils in ThreeSwift."
---

```swift title="Declaration"
public final class TSWBlurShaderUtils: NSObject
```

## Methods

### createSampleWeights

```swift title="Declaration"
public static func createSampleWeights(_ kernelRadius: Int, _ stdDev: Float) -> [Float]
```

### createSampleOffsets

```swift title="Declaration"
public static func createSampleOffsets(_ kernelRadius: Int, _ uvIncrement: TSWVector2) -> [TSWVector2]
```

### configure

```swift title="Declaration"
public static func configure(
    _ pass: TSWShaderPass,
    kernelRadius: Int,
    stdDev: Float,
    uvIncrement: TSWVector2,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWAnimationPostEffectsFacades.swift` and module `ThreeSwift`.

