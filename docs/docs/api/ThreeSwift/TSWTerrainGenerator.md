---
title: "TSWTerrainGenerator"
sidebar_label: "TSWTerrainGenerator"
description: "Public class TSWTerrainGenerator in ThreeSwift."
---

```swift title="Declaration"
public final class TSWTerrainGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### seed

```swift title="Declaration"
@objc public var seed: Float
```

### size

```swift title="Declaration"
@objc public var size: Float
```

### segments

```swift title="Declaration"
@objc public var segments: Int
```

### heightScale

```swift title="Declaration"
@objc public var heightScale: Float
```

### octaves

```swift title="Declaration"
@objc public var octaves: Int
```

### talusPasses

```swift title="Declaration"
@objc public var talusPasses: Int
```

### minY

```swift title="Declaration"
@objc public var minY: Float
```

### maxY

```swift title="Declaration"
@objc public var maxY: Float
```

## Methods

### build

```swift title="Declaration"
@objc public func build() -> TSWGroup
```

### sampleHeight

```swift title="Declaration"
@objc(sampleHeightX:z:) public func sampleHeight(_ x: Float, _ z: Float) -> Float
```

### sampleSlope

```swift title="Declaration"
@objc(sampleSlopeX:z:) public func sampleSlope(_ x: Float, _ z: Float) -> Float
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWTerrainGenerator.swift` and module `ThreeSwift`.

