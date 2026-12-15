---
title: "WoodNodeMaterial"
sidebar_label: "WoodNodeMaterial"
description: "A procedural node material with selectable wood genus and finish."
---

```swift title="Declaration"
public final class WoodNodeMaterial: NodeMaterial
```

A procedural node material with selectable wood genus and finish.

```js
const material = WoodNodeMaterial.fromPreset( 'cherry', 'gloss' );
```

```swift
let material = WoodNodeMaterial.fromPreset("cherry", "gloss")
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(genus: String = "teak", finish: String = "raw")
```

### init (3)

```swift title="Declaration"
public convenience init(preset: WoodPreset)
```

## Properties

### isWoodNodeMaterial

```swift title="Declaration"
public let isWoodNodeMaterial = true
```

### genus

```swift title="Declaration"
public var genus: String
```

### finish

```swift title="Declaration"
public var finish: String
```

### transformationMatrix

```swift title="Declaration"
public var transformationMatrix: Matrix4
```

### centerSize

```swift title="Declaration"
public var centerSize: Float
```

### largeWarpScale

```swift title="Declaration"
public var largeWarpScale: Float
```

### largeGrainStretch

```swift title="Declaration"
public var largeGrainStretch: Float
```

### smallWarpStrength

```swift title="Declaration"
public var smallWarpStrength: Float
```

### smallWarpScale

```swift title="Declaration"
public var smallWarpScale: Float
```

### fineWarpStrength

```swift title="Declaration"
public var fineWarpStrength: Float
```

### fineWarpScale

```swift title="Declaration"
public var fineWarpScale: Float
```

### ringThickness

```swift title="Declaration"
public var ringThickness: Float
```

### ringBias

```swift title="Declaration"
public var ringBias: Float
```

### ringSizeVariance

```swift title="Declaration"
public var ringSizeVariance: Float
```

### ringVarianceScale

```swift title="Declaration"
public var ringVarianceScale: Float
```

### barkThickness

```swift title="Declaration"
public var barkThickness: Float
```

### splotchScale

```swift title="Declaration"
public var splotchScale: Float
```

### splotchIntensity

```swift title="Declaration"
public var splotchIntensity: Float
```

### cellScale

```swift title="Declaration"
public var cellScale: Float
```

### cellSize

```swift title="Declaration"
public var cellSize: Float
```

### darkGrainColor

```swift title="Declaration"
public var darkGrainColor: Color
```

### lightGrainColor

```swift title="Declaration"
public var lightGrainColor: Color
```

### clearcoat

```swift title="Declaration"
public var clearcoat: Float
```

### clearcoatRoughness

```swift title="Declaration"
public var clearcoatRoughness: Float
```

### clearcoatDarken

```swift title="Declaration"
public var clearcoatDarken: Float
```

## Methods

### fromPreset

```swift title="Declaration"
public static func fromPreset(_ genus: String = "teak", _ finish: String = "raw") -> WoodNodeMaterial
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Materials/WoodNodeMaterial.swift` and module `ThreeNodes`.

