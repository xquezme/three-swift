---
title: "UnwrapUVsResult"
sidebar_label: "UnwrapUVsResult"
description: "The result of an unwrap pass."
---

```swift title="Declaration"
public struct UnwrapUVsResult: Sendable
```

The result of an unwrap pass.

## Properties

### attribute

```swift title="Declaration"
public var attribute: GeometryAttributeName
```

### resolution

```swift title="Declaration"
public var resolution: Int
```

### padding

```swift title="Declaration"
public var padding: Int
```

### texelsPerUnit

```swift title="Declaration"
public var texelsPerUnit: Float
```

### charts

```swift title="Declaration"
public var charts: [Rect2]
```

### meshes

```swift title="Declaration"
public var meshes: [UnwrapUVsMesh]
```

### warnings

```swift title="Declaration"
public var warnings: UnwrapUVsWarnings
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/UnwrapUVs.swift` and module `ThreeHelpers`.

