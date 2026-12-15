---
title: "VXGITriangleCollection"
sidebar_label: "VXGITriangleCollection"
description: "The flat world-space triangle records and triangle count."
---

```swift title="Declaration"
public struct VXGITriangleCollection: Sendable
```

The flat world-space triangle records and triangle count.

## Initializers

### init

```swift title="Declaration"
public init(data: [Float] = [], count: Int? = nil)
```

## Properties

### data

```swift title="Declaration"
public var data: [Float]
```

The triangle records with `TRIANGLE_STRIDE` floats per triangle.

### count

```swift title="Declaration"
public var count: Int
```

The number of triangle records.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

