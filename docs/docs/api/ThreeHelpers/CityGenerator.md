---
title: "CityGenerator"
sidebar_label: "CityGenerator"
description: "Generates a city block grid with towers, sidewalks, roads, and street furniture."
---

```swift title="Declaration"
public final class CityGenerator
```

Generates a city block grid with towers, sidewalks, roads, and street furniture.

```js
const city = new CityGenerator( { blocksX: 2, blocksZ: 2 } ).build();
```

```swift
let city = CityGenerator(parameters: options).build()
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
public var seed: Float = 1
```

##### street

```swift title="Declaration"
public var street: Float = 22
```

##### lot

```swift title="Declaration"
public var lot: Float = 30
```

##### lotsX

```swift title="Declaration"
public var lotsX: Int = 3
```

##### lotsZ

```swift title="Declaration"
public var lotsZ: Int = 2
```

##### blocksX

```swift title="Declaration"
public var blocksX: Int = 2
```

##### blocksZ

```swift title="Declaration"
public var blocksZ: Int = 2
```

##### curbHeight

```swift title="Declaration"
public var curbHeight: Float = 0.15
```

##### curbRadius

```swift title="Declaration"
public var curbRadius: Float = 5
```

##### sidewalkWidth

```swift title="Declaration"
public var sidewalkWidth: Float = 5
```

### Layout

```swift title="Declaration"
public struct Layout: Sendable
```

Derived block and city dimensions.

#### Properties

##### street

```swift title="Declaration"
public let street: Float
```

##### lot

```swift title="Declaration"
public let lot: Float
```

##### lotsX

```swift title="Declaration"
public let lotsX: Int
```

##### lotsZ

```swift title="Declaration"
public let lotsZ: Int
```

##### blocksX

```swift title="Declaration"
public let blocksX: Int
```

##### blocksZ

```swift title="Declaration"
public let blocksZ: Int
```

##### blockW

```swift title="Declaration"
public let blockW: Float
```

##### blockD

```swift title="Declaration"
public let blockD: Float
```

##### sidewalkWidth

```swift title="Declaration"
public let sidewalkWidth: Float
```

##### innerLotX

```swift title="Declaration"
public let innerLotX: Float
```

##### innerLotZ

```swift title="Declaration"
public let innerLotZ: Float
```

##### cityW

```swift title="Declaration"
public let cityW: Float
```

##### cityD

```swift title="Declaration"
public let cityD: Float
```

### Tower

```swift title="Declaration"
public struct Tower: Sendable
```

A tower box recorded during build for proxy generation.

#### Properties

##### x

```swift title="Declaration"
public var x: Float
```

##### y

```swift title="Declaration"
public var y: Float
```

##### z

```swift title="Declaration"
public var z: Float
```

##### w

```swift title="Declaration"
public var w: Float
```

##### h

```swift title="Declaration"
public var h: Float
```

##### d

```swift title="Declaration"
public var d: Float
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Options = Options())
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

### layout

```swift title="Declaration"
public private(set) var layout: Layout
```

### generators

```swift title="Declaration"
public var generators: [SkyscraperGenerator] = []
```

### towers

```swift title="Declaration"
public var towers: [Tower] = []
```

### group

```swift title="Declaration"
public var group: Group?
```

## Methods

### build

```swift title="Declaration"
public func build(materials: [String: Material] = [:]) -> Group
```

Builds the city group and returns it.

### buildProxy

```swift title="Declaration"
public func buildProxy() -> InstancedMesh
```

Builds a simple instanced box proxy for the generated towers.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated geometry and groups.

### createBuildingMaterial

```swift title="Declaration"
public func createBuildingMaterial(seed: Float = 0) -> MeshStandardMaterial
```

Creates a standard building material for city blocks.

### createRoadMaterial

```swift title="Declaration"
public func createRoadMaterial() -> MeshStandardMaterial
```

Creates a standard road surface material for city blocks.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Generators/CityGenerator.swift` and module `ThreeHelpers`.

