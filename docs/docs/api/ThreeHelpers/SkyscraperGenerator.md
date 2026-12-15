---
title: "SkyscraperGenerator"
sidebar_label: "SkyscraperGenerator"
description: "A procedural masonry skyscraper generator."
---

```swift title="Declaration"
public final class SkyscraperGenerator
```

A procedural masonry skyscraper generator.

```js
const tower = new SkyscraperGenerator( { seed: 35 } ).build();
```

```swift
let tower = SkyscraperGenerator(parameters: options).build()
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Generator defaults matching the Three.js parameter set.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### seed

```swift title="Declaration"
public var seed: Float = 35
```

##### totalHeight

```swift title="Declaration"
public var totalHeight: Float = 140
```

##### floorHeight

```swift title="Declaration"
public var floorHeight: Float = 4
```

##### bayWidth

```swift title="Declaration"
public var bayWidth: Float = 2.6
```

##### stringCourseEvery

```swift title="Declaration"
public var stringCourseEvery: Int = 6
```

##### chamferWidth

```swift title="Declaration"
public var chamferWidth: Float = 4
```

##### chamferCornerX

```swift title="Declaration"
public var chamferCornerX: Float = 1
```

##### chamferCornerZ

```swift title="Declaration"
public var chamferCornerZ: Float = 1
```

##### setbackDepth

```swift title="Declaration"
public var setbackDepth: Float = 1.5
```

##### acChance

```swift title="Declaration"
public var acChance: Float = 0.12
```

##### width

```swift title="Declaration"
public var width: Float = 24
```

##### depth

```swift title="Declaration"
public var depth: Float = 24
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Options = Options(), material: Material? = nil)
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults = Options()
```

### parameters

```swift title="Declaration"
public var parameters: Options
```

### material

```swift title="Declaration"
public var material: Material?
```

### mesh

```swift title="Declaration"
public var mesh: Mesh?
```

## Methods

### setParameters

```swift title="Declaration"
public func setParameters(_ update: (inout Options) -> Void) -> SkyscraperGenerator
```

### build

```swift title="Declaration"
public func build() -> Mesh
```

Builds a tower mesh from the current parameters.

### rebuild

```swift title="Declaration"
public func rebuild() -> Mesh
```

Rebuilds the tower mesh.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated geometry and mesh resources.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Generators/SkyscraperGenerator.swift` and module `ThreeHelpers`.

