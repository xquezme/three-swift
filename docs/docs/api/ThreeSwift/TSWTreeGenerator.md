---
title: "TSWTreeGenerator"
sidebar_label: "TSWTreeGenerator"
description: "Public class TSWTreeGenerator in ThreeSwift."
---

```swift title="Declaration"
public final class TSWTreeGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMaterial:) public init(material: TSWMaterial)
```

## Properties

### seed

```swift title="Declaration"
@objc public var seed: Float
```

### levels

```swift title="Declaration"
@objc public var levels: Int
```

### trunkLength

```swift title="Declaration"
@objc public var trunkLength: Float
```

### trunkRadius

```swift title="Declaration"
@objc public var trunkRadius: Float
```

### radialSegments

```swift title="Declaration"
@objc public var radialSegments: Int
```

### minLength

```swift title="Declaration"
@objc public var minLength: Float
```

## Methods

### build

```swift title="Declaration"
@objc public func build() -> TSWMesh
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWTreeGenerator.swift` and module `ThreeSwift`.

