---
title: "ColladaMatrixKeyframe"
sidebar_label: "ColladaMatrixKeyframe"
description: "A matrix animation keyframe with optional matrix elements."
---

```swift title="Declaration"
public struct ColladaMatrixKeyframe: Sendable, Equatable
```

A matrix animation keyframe with optional matrix elements.

## Properties

### time

```swift title="Declaration"
public var time: Float
```

The keyframe time.

### value

```swift title="Declaration"
public var value: [Float?]
```

The matrix elements with missing entries.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

