---
title: "TreeGenerator"
sidebar_label: "TreeGenerator"
description: "A procedural tree mesh generator using tapered tube branches."
---

```swift title="Declaration"
public final class TreeGenerator
```

A procedural tree mesh generator using tapered tube branches.

```js
const tree = new TreeGenerator().setSeed( 1 ).setLevels( 4 ).build();
```

```swift
let tree = TreeGenerator().setSeed(1).setLevels(4).build()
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

##### levels

```swift title="Declaration"
public var levels: Int = 4
```

##### children

```swift title="Declaration"
public var children: [Int] = [3, 12, 8]
```

##### branchAngle

```swift title="Declaration"
public var branchAngle: [Float] = [38, 50, 58]
```

##### angleVariance

```swift title="Declaration"
public var angleVariance: Float = 14
```

##### lengthRatio

```swift title="Declaration"
public var lengthRatio: Float = 0.62
```

##### lengthVariance

```swift title="Declaration"
public var lengthVariance: Float = 0
```

##### branchLengthFalloff

```swift title="Declaration"
public var branchLengthFalloff: Float = 0
```

##### trunkLength

```swift title="Declaration"
public var trunkLength: Float = 9
```

##### trunkRadius

```swift title="Declaration"
public var trunkRadius: Float = 0.42
```

##### taper

```swift title="Declaration"
public var taper: Float = 0.55
```

##### taperCurve

```swift title="Declaration"
public var taperCurve: Float = 0.7
```

##### rootFlare

```swift title="Declaration"
public var rootFlare: Float = 0.6
```

##### flareFrac

```swift title="Declaration"
public var flareFrac: Float = 0.18
```

##### radiusExponent

```swift title="Declaration"
public var radiusExponent: Float = 2.3
```

##### minRadius

```swift title="Declaration"
public var minRadius: Float = 0.05
```

##### minLength

```swift title="Declaration"
public var minLength: Float = 0.6
```

##### droop

```swift title="Declaration"
public var droop: Float = 0.05
```

##### upPull

```swift title="Declaration"
public var upPull: Float = 0.3
```

##### gnarl

```swift title="Declaration"
public var gnarl: [Float] = [0.05, 0.16, 0.26, 0.32]
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: Int = 6
```

##### sectionLength

```swift title="Declaration"
public var sectionLength: Float = 1.3
```

##### childStart

```swift title="Declaration"
public var childStart: Float = 0.12
```

##### trunkClear

```swift title="Declaration"
public var trunkClear: Float = 0.25
```

## Initializers

### init

```swift title="Declaration"
public init(material: Material? = nil)
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults = Options()
```

### material

```swift title="Declaration"
public var material: Material?
```

### parameters

```swift title="Declaration"
public var parameters = Options()
```

## Methods

### setSeed

```swift title="Declaration"
@discardableResult public func setSeed(_ value: Float) -> TreeGenerator
```

### setLevels

```swift title="Declaration"
@discardableResult public func setLevels(_ value: Int) -> TreeGenerator
```

### setChildren

```swift title="Declaration"
@discardableResult public func setChildren(_ value: [Int]) -> TreeGenerator
```

### setBranchAngle

```swift title="Declaration"
@discardableResult public func setBranchAngle(_ value: [Float]) -> TreeGenerator
```

### setAngleVariance

```swift title="Declaration"
@discardableResult public func setAngleVariance(_ value: Float) -> TreeGenerator
```

### setLengthRatio

```swift title="Declaration"
@discardableResult public func setLengthRatio(_ value: Float) -> TreeGenerator
```

### setLengthVariance

```swift title="Declaration"
@discardableResult public func setLengthVariance(_ value: Float) -> TreeGenerator
```

### setBranchLengthFalloff

```swift title="Declaration"
@discardableResult public func setBranchLengthFalloff(_ value: Float) -> TreeGenerator
```

### setTrunkLength

```swift title="Declaration"
@discardableResult public func setTrunkLength(_ value: Float) -> TreeGenerator
```

### setTrunkRadius

```swift title="Declaration"
@discardableResult public func setTrunkRadius(_ value: Float) -> TreeGenerator
```

### setTaper

```swift title="Declaration"
@discardableResult public func setTaper(_ value: Float) -> TreeGenerator
```

### setTaperCurve

```swift title="Declaration"
@discardableResult public func setTaperCurve(_ value: Float) -> TreeGenerator
```

### setRootFlare

```swift title="Declaration"
@discardableResult public func setRootFlare(_ value: Float) -> TreeGenerator
```

### setFlareFrac

```swift title="Declaration"
@discardableResult public func setFlareFrac(_ value: Float) -> TreeGenerator
```

### setRadiusExponent

```swift title="Declaration"
@discardableResult public func setRadiusExponent(_ value: Float) -> TreeGenerator
```

### setMinRadius

```swift title="Declaration"
@discardableResult public func setMinRadius(_ value: Float) -> TreeGenerator
```

### setMinLength

```swift title="Declaration"
@discardableResult public func setMinLength(_ value: Float) -> TreeGenerator
```

### setDroop

```swift title="Declaration"
@discardableResult public func setDroop(_ value: Float) -> TreeGenerator
```

### setUpPull

```swift title="Declaration"
@discardableResult public func setUpPull(_ value: Float) -> TreeGenerator
```

### setGnarl

```swift title="Declaration"
@discardableResult public func setGnarl(_ value: [Float]) -> TreeGenerator
```

### setRadialSegments

```swift title="Declaration"
@discardableResult public func setRadialSegments(_ value: Int) -> TreeGenerator
```

### setSectionLength

```swift title="Declaration"
@discardableResult public func setSectionLength(_ value: Float) -> TreeGenerator
```

### setChildStart

```swift title="Declaration"
@discardableResult public func setChildStart(_ value: Float) -> TreeGenerator
```

### setTrunkClear

```swift title="Declaration"
@discardableResult public func setTrunkClear(_ value: Float) -> TreeGenerator
```

### build

```swift title="Declaration"
public func build() -> Mesh
```

Builds a fresh tree mesh from the current parameters.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Generators/TreeGenerator.swift` and module `ThreeHelpers`.

