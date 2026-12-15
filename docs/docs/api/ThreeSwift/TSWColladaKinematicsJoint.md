---
title: "TSWColladaKinematicsJoint"
sidebar_label: "TSWColladaKinematicsJoint"
description: "Public class TSWColladaKinematicsJoint in ThreeSwift."
---

```swift title="Declaration"
public final class TSWColladaKinematicsJoint: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### sid

```swift title="Declaration"
@objc public var sid: String? = nil
```

### name

```swift title="Declaration"
@objc public var name: String = ""
@objc public var axis: TSWVector3 = TSWVector3()
```

### limits

```swift title="Declaration"
@objc public var limits: TSWColladaJointLimits = TSWColladaJointLimits()
```

### type

```swift title="Declaration"
@objc public var type: String = ""
@objc public var isStatic: Bool = false
```

### zeroPosition

```swift title="Declaration"
@objc public var zeroPosition: Float = 0
```

### middlePosition

```swift title="Declaration"
@objc public var middlePosition: Float = 0
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades1.swift` and module `ThreeSwift`.

