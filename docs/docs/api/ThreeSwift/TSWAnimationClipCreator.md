---
title: "TSWAnimationClipCreator"
sidebar_label: "TSWAnimationClipCreator"
description: "Public class TSWAnimationClipCreator in ThreeSwift."
---

```swift title="Declaration"
public final class TSWAnimationClipCreator: NSObject
```

## Methods

### createRotationAnimation

```swift title="Declaration"
@objc(createRotationAnimation:axis:) public static func createRotationAnimation(
    _ period: Float,
    axis: String,
) -> TSWAnimationClip
```

### createScaleAxisAnimation

```swift title="Declaration"
@objc(createScaleAxisAnimation:axis:) public static func createScaleAxisAnimation(
    _ period: Float,
    axis: String,
) -> TSWAnimationClip
```

### createShakeAnimation

```swift title="Declaration"
@objc(createShakeAnimation:shakeScale:) public static func createShakeAnimation(
    _ duration: Float,
    shakeScale: TSWVector3,
) -> TSWAnimationClip
```

### createVisibilityAnimation

```swift title="Declaration"
@objc(createVisibilityAnimation:) public static func createVisibilityAnimation(
    _ duration: Float
) -> TSWAnimationClip
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWPostprocessingShaderFacades3.swift` and module `ThreeSwift`.

