---
title: "TSWWorldUVGenerator"
sidebar_label: "TSWWorldUVGenerator"
description: "Public class TSWWorldUVGenerator in ThreeSwift."
---

```swift title="Declaration"
public final class TSWWorldUVGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### generateTopUV

```swift title="Declaration"
public func generateTopUV(
    _ geometry: TSWGeometry,
    _ vertices: [Float],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
) -> [TSWVector2]
```

### generateSideWallUV

```swift title="Declaration"
public func generateSideWallUV(
    _ geometry: TSWGeometry,
    _ vertices: [Float],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
    _ indexD: Int,
) -> [TSWVector2]
```

Defined in `Packages/ThreeRendering/Sources/ThreeGeometries/ObjC/TSWGeometryFacades.swift` and module `ThreeSwift`.

