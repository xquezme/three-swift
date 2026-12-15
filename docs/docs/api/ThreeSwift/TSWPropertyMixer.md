---
title: "TSWPropertyMixer"
sidebar_label: "TSWPropertyMixer"
description: "Public class TSWPropertyMixer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWPropertyMixer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(binding: TSWPropertyBinding, typeName: TSWKeyframeValueType, valueSize: Int)
```

## Properties

### valueSize

```swift title="Declaration"
@objc public var valueSize: Int
```

### buffer

```swift title="Declaration"
@objc public var buffer: [Float]
```

### cumulativeWeight

```swift title="Declaration"
@objc public var cumulativeWeight: Float
```

### cumulativeWeightAdditive

```swift title="Declaration"
@objc public var cumulativeWeightAdditive: Float
```

### useCount

```swift title="Declaration"
@objc public var useCount: Int
```

### referenceCount

```swift title="Declaration"
@objc public var referenceCount: Int
```

### valueTypeName

```swift title="Declaration"
@objc public var valueTypeName: TSWKeyframeValueType
```

## Methods

### accumulate

```swift title="Declaration"
public func accumulate(_ accuIndex: Int, _ weight: Float)
```

### accumulateAdditive

```swift title="Declaration"
public func accumulateAdditive(_ weight: Float)
```

### apply

```swift title="Declaration"
public func apply(_ accuIndex: Int)
```

### saveOriginalState

```swift title="Declaration"
@objc public func saveOriginalState()
```

### restoreOriginalState

```swift title="Declaration"
@objc public func restoreOriginalState()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWAnimationPostEffectsFacades.swift` and module `ThreeSwift`.

