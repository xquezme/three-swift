---
title: "MetalQualitySettings"
sidebar_label: "MetalQualitySettings"
description: "Optional quality controls for pacing shadow updates, environment refreshes, and upload bytes."
---

```swift title="Declaration"
public struct MetalQualitySettings: Sendable, Equatable
```

Optional quality controls for pacing shadow updates, environment refreshes, and upload bytes.

Every default preserves Three.js rendering behavior. Enable `adaptsToDeviceConditions` to
let the renderer reduce optional work when the device reports thermal pressure or low power
mode.

```swift
var quality = MetalQualitySettings()
quality.adaptsToDeviceConditions = true
renderer.qualitySettings = quality
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates default quality settings that preserve normal rendering.

### init (2)

```swift title="Declaration"
public init(
    shadowUpdateInterval: Int = 1,
    environmentRefreshInterval: Int = 1,
    uploadBudgetBytes: Int = 0,
    adaptsToDeviceConditions: Bool = false,
)
```

Creates quality settings with explicit values.

## Properties

### shadowUpdateInterval

```swift title="Declaration"
public var shadowUpdateInterval: Int = 1
```

Render shadow maps at most once per interval in frames. One updates every frame.

### environmentRefreshInterval

```swift title="Declaration"
public var environmentRefreshInterval: Int = 1
```

Regenerate environment PMREM maps at most once per interval in frames. One updates every frame.

### uploadBudgetBytes

```swift title="Declaration"
public var uploadBudgetBytes: Int = 0
```

Maximum geometry and texture upload bytes per frame. Zero removes the limit.

### adaptsToDeviceConditions

```swift title="Declaration"
public var adaptsToDeviceConditions: Bool = false
```

Whether thermal pressure and low power mode can reduce optional work.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Core/MetalQuality.swift` and module `ThreeRenderMetal`.

