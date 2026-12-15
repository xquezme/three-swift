---
title: "TSWSculptorTools"
sidebar_label: "TSWSculptorTools"
description: "Public class TSWSculptorTools in ThreeSwift."
---

```swift title="Declaration"
public final class TSWSculptorTools: NSObject
```

## Methods

### areaCenter

```swift title="Declaration"
@objc(areaCenterWithMesh:vertices:) public static func areaCenter(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
) -> TSWVector3
```

### areaNormal

```swift title="Declaration"
@objc(areaNormalWithMesh:vertices:) public static func areaNormal(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
) -> TSWVector3?
```

### toolBrush

```swift title="Declaration"
public static func toolBrush(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
    normal: TSWVector3,
    center: TSWVector3,
    radiusSq: Float,
    strength: Float,
    negative: Bool,
)
```

### toolSmooth

```swift title="Declaration"
@objc(toolSmoothWithMesh:vertices:strength:) public static func toolSmooth(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
    strength: Float,
)
```

### toolInflate

```swift title="Declaration"
@objc(toolInflateWithMesh:vertices:center:radiusSq:strength:negative:) public static func toolInflate(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
    center: TSWVector3,
    radiusSq: Float,
    strength: Float,
    negative: Bool,
)
```

### toolPinch

```swift title="Declaration"
@objc(toolPinchWithMesh:vertices:center:radiusSq:strength:negative:) public static func toolPinch(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
    center: TSWVector3,
    radiusSq: Float,
    strength: Float,
    negative: Bool,
)
```

### toolDrag

```swift title="Declaration"
@objc(toolDragWithMesh:vertices:center:radiusSq:dragDir:) public static func toolDrag(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
    center: TSWVector3,
    radiusSq: Float,
    dragDir: TSWVector3,
)
```

### toolScale

```swift title="Declaration"
@objc(toolScaleWithMesh:vertices:center:radiusSq:deltaScale:) public static func toolScale(
    _ mesh: TSWSculptorMesh,
    _ vertices: [Int],
    center: TSWVector3,
    radiusSq: Float,
    deltaScale: Float,
)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWSculptorMesh.swift` and module `ThreeSwift`.

