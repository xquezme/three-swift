---
title: "ColladaCameraParameters"
sidebar_label: "ColladaCameraParameters"
description: "Parsed camera projection parameters."
---

```swift title="Declaration"
public struct ColladaCameraParameters: Sendable, Equatable
```

Parsed camera projection parameters.

## Properties

### xfov

```swift title="Declaration"
public var xfov: Float?
```

The horizontal field of view.

### yfov

```swift title="Declaration"
public var yfov: Float?
```

The vertical field of view.

### xmag

```swift title="Declaration"
public var xmag: Float?
```

The horizontal magnification.

### ymag

```swift title="Declaration"
public var ymag: Float?
```

The vertical magnification.

### znear

```swift title="Declaration"
public var znear: Float?
```

The near clip plane.

### zfar

```swift title="Declaration"
public var zfar: Float?
```

The far clip plane.

### aspectRatio

```swift title="Declaration"
public var aspectRatio: Float?
```

The aspect ratio.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

