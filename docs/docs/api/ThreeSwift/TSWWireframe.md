---
title: "TSWWireframe"
sidebar_label: "TSWWireframe"
description: "Public class TSWWireframe in ThreeSwift."
---

```swift title="Declaration"
public final class TSWWireframe: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithGeometry:material:) public init(geometry: TSWGeometry, material: TSWLineMaterial)
```

## Properties

### isWireframe

```swift title="Declaration"
@objc public var isWireframe: Bool
```

## Methods

### setPositions

```swift title="Declaration"
@objc(setPositions:) public func setPositions(_ positions: [Float])
```

### setColors

```swift title="Declaration"
@objc(setColors:) public func setColors(_ colors: [Float])
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWFatLineObjects.swift` and module `ThreeSwift`.

