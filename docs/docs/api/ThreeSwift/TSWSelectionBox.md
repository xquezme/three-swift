---
title: "TSWSelectionBox"
sidebar_label: "TSWSelectionBox"
description: "Public class TSWSelectionBox in ThreeSwift."
---

```swift title="Declaration"
public final class TSWSelectionBox: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(camera: TSWObject3D, scene: TSWScene)
```

### init (2)

```swift title="Declaration"
public init(camera: TSWObject3D, scene: TSWScene, deep: Float)
```

## Properties

### startPoint

```swift title="Declaration"
@objc public var startPoint: TSWVector3
```

### endPoint

```swift title="Declaration"
@objc public var endPoint: TSWVector3
```

### deep

```swift title="Declaration"
@objc public var deep: Float
```

### collection

```swift title="Declaration"
@objc public var collection: [TSWObject3D]
```

### instances

```swift title="Declaration"
@objc public var instances: [String: [Int]]
```

### batches

```swift title="Declaration"
@objc public var batches: [String: [Int]]
```

## Methods

### select

```swift title="Declaration"
public func select(startPoint: TSWVector3, endPoint: TSWVector3) -> [TSWObject3D]
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelpers.swift` and module `ThreeSwift`.

