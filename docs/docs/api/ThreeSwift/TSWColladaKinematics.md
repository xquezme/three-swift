---
title: "TSWColladaKinematics"
sidebar_label: "TSWColladaKinematics"
description: "Public class TSWColladaKinematics in ThreeSwift."
---

```swift title="Declaration"
public final class TSWColladaKinematics: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### joints

```swift title="Declaration"
@objc public var joints: [String: TSWColladaKinematicsJoint]?
```

## Methods

### getJointValue

```swift title="Declaration"
@objc(getJointValue:) public func getJointValue(_ jointIndex: String) -> NSNumber?
```

### setJointValue

```swift title="Declaration"
@objc(setJointValue:value:) public func setJointValue(_ jointIndex: String, _ jointValue: Float)
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/ObjC/TSWLoaderFacades1.swift` and module `ThreeSwift`.

