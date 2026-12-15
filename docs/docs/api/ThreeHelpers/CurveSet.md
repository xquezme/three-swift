---
title: "CurveSet"
sidebar_label: "CurveSet"
description: "The master and per-channel tone curves."
---

```swift title="Declaration"
public struct CurveSet: Sendable, Equatable, Codable
```

The master and per-channel tone curves.

## Properties

### rgb

```swift title="Declaration"
public var rgb: [MetalPoint] = [MetalPoint(x: 0, y: 0), MetalPoint(x: 1, y: 1)]
```

The master RGB curve.

### red

```swift title="Declaration"
public var red: [MetalPoint] = [MetalPoint(x: 0, y: 0), MetalPoint(x: 1, y: 1)]
```

The red curve.

### green

```swift title="Declaration"
public var green: [MetalPoint] = [MetalPoint(x: 0, y: 0), MetalPoint(x: 1, y: 1)]
```

The green curve.

### blue

```swift title="Declaration"
public var blue: [MetalPoint] = [MetalPoint(x: 0, y: 0), MetalPoint(x: 1, y: 1)]
```

The blue curve.

### identity

```swift title="Declaration"
public static let identity = CurveSet()
```

A linear identity curve.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(channel: CurveChannel) -> [MetalPoint]
```

Returns the point list for a channel.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

