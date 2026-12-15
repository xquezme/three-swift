---
title: "LightProbeGridWebGLBakeOptions"
sidebar_label: "LightProbeGridWebGLBakeOptions"
description: "Options for baking a LightProbeGridWebGL probe atlas."
---

```swift title="Declaration"
public struct LightProbeGridWebGLBakeOptions: Sendable, Equatable
```

Options for baking a `LightProbeGridWebGL` probe atlas.

## Initializers

### init

```swift title="Declaration"
public init(
    cubemapSize: Int = 8,
    near: Float = 0.1,
    far: Float = 100,
    bounces: Int = 0,
    start: Int = 0,
    count: Int? = nil,
    pass: Int = 0,
)
```

Creates bake options with the default values.

## Properties

### cubemapSize

```swift title="Declaration"
public var cubemapSize: Int
```

The cubemap face size in pixels.

### near

```swift title="Declaration"
public var near: Float
```

The near plane distance for cubemap renders.

### far

```swift title="Declaration"
public var far: Float
```

The far plane distance for cubemap renders.

### bounces

```swift title="Declaration"
public var bounces: Int
```

The number of indirect bounce passes.

### start

```swift title="Declaration"
public var start: Int
```

The first probe index to bake.

### count

```swift title="Declaration"
public var count: Int?
```

The number of probes to bake. `nil` bakes the remaining probes.

### pass

```swift title="Declaration"
public var pass: Int
```

The indirect pass index.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Lights/LightProbeGridWebGLBakeOptions.swift` and module `ThreeHelpers`.

