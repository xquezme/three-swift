---
title: "TSWPerspectiveCamera"
sidebar_label: "TSWPerspectiveCamera"
description: "An Objective-C compatible perspective camera."
---

```swift title="Declaration"
public final class TSWPerspectiveCamera: TSWObject3D
```

An Objective-C compatible perspective camera.

## Initializers

### init

```swift title="Declaration"
@objc public init(fov: Float, aspect: Float, near: Float, far: Float)
```

## Properties

### fov

```swift title="Declaration"
@objc public var fov: Float
```

The camera vertical field of view in degrees.

### aspect

```swift title="Declaration"
@objc public var aspect: Float
```

The camera aspect ratio.

### near

```swift title="Declaration"
@objc public var near: Float
```

The near clipping plane.

### far

```swift title="Declaration"
@objc public var far: Float
```

The far clipping plane.

## Methods

### lookAt

```swift title="Declaration"
public func lookAt(x: Float, y: Float, z: Float)
```

Looks at a point in world space.

Defined in `Sources/ThreeObjC/ThreeObjC.swift` and module `ThreeObjC`.

