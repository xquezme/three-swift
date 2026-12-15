---
title: "ColladaTransformData"
sidebar_label: "ColladaTransformData"
description: "A parsed transform value stored on a node."
---

```swift title="Declaration"
public struct ColladaTransformData: Sendable, Equatable
```

A parsed transform value stored on a node.

## Properties

### type

```swift title="Declaration"
public var type: String = ""
/// The matrix elements.
```

The transform element name.

### array

```swift title="Declaration"
public var array: [Float]?
```

### x

```swift title="Declaration"
public var x: Float?
```

The X translation or scale.

### y

```swift title="Declaration"
public var y: Float?
```

The Y translation or scale.

### z

```swift title="Declaration"
public var z: Float?
```

The Z translation or scale.

### axis

```swift title="Declaration"
public var axis: [Float]?
```

The rotation axis.

### angle

```swift title="Declaration"
public var angle: Float?
```

The rotation angle in degrees.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

