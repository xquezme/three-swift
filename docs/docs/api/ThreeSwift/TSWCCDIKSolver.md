---
title: "TSWCCDIKSolver"
sidebar_label: "TSWCCDIKSolver"
description: "Public class TSWCCDIKSolver in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCCDIKSolver: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(mesh: TSWSkinnedMesh, iks: [TSWCCDIKIK])
```

### init (2)

```swift title="Declaration"
public convenience init(mesh: TSWSkinnedMesh)
```

## Properties

### mesh

```swift title="Declaration"
@objc public var mesh: TSWSkinnedMesh
```

### iks

```swift title="Declaration"
@objc public var iks: [TSWCCDIKIK]
```

## Methods

### update

```swift title="Declaration"
@objc public func update()
```

### update (2)

```swift title="Declaration"
public func update(globalBlendFactor: Float)
```

### updateOne

```swift title="Declaration"
public func updateOne(_ ik: TSWCCDIKIK, overrideBlend: Float)
```

### createHelper

```swift title="Declaration"
public func createHelper(_ sphereSize: Float) -> TSWCCDIKHelper
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeAnimation/ObjC/TSWAnimation.swift` and module `ThreeSwift`.

