---
title: "SimplexNoise"
sidebar_label: "SimplexNoise"
description: "A simplex noise generator based on Stefan Gustavson's algorithm."
---

```swift title="Declaration"
public struct SimplexNoise: Sendable
```

A simplex noise generator based on Stefan Gustavson's algorithm.

```js
const simplex = new SimplexNoise();
const value = simplex.noise( 1, 2 );
```

```swift
let simplex = SimplexNoise()
let value = simplex.noise(1, 2)
```

## Initializers

### init

```swift title="Declaration"
public init(random: () -> Float =
```

Creates a simplex noise generator.

- Parameter random: A generator that returns values in the range `0..<1`.
  Defaults to `Float.random(in: 0..<1)`.

## Properties

### grad3

```swift title="Declaration"
public let grad3: [SIMD3<Float>]
```

The 3D gradient table used by 2D and 3D noise.

### grad4

```swift title="Declaration"
public let grad4: [SIMD4<Float>]
```

The 4D gradient table used by 4D noise.

### p

```swift title="Declaration"
public let p: [Int]
```

The base permutation table.

### perm

```swift title="Declaration"
public let perm: [Int]
```

The doubled permutation table.

### simplex

```swift title="Declaration"
public let simplex: [SIMD4<Int>]
```

The simplex lookup table for 4D noise.

## Methods

### noise

```swift title="Declaration"
public func noise(_ xin: Float, _ yin: Float) -> Float
```

Returns 2D simplex noise at the given point.

### noise3d

```swift title="Declaration"
public func noise3d(_ xin: Float, _ yin: Float, _ zin: Float) -> Float
```

Returns 3D simplex noise at the given point.

### noise4d

```swift title="Declaration"
public func noise4d(_ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Float
```

Returns 4D simplex noise at the given point.

Defined in `Packages/ThreeFoundation/Sources/ThreeMath/Noise/SimplexNoise.swift` and module `ThreeMath`.

