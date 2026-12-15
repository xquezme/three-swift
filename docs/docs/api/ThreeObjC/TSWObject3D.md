---
title: "TSWObject3D"
sidebar_label: "TSWObject3D"
description: "An Objective-C compatible wrapper around a ThreeSwift scene graph object."
---

```swift title="Declaration"
public class TSWObject3D: NSObject
```

An Objective-C compatible wrapper around a ThreeSwift scene graph object.

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

The object name.

### visible

```swift title="Declaration"
@objc public var visible: Bool
```

Whether the object is visible.

## Methods

### setPosition

```swift title="Declaration"
public func setPosition(x: Float, y: Float, z: Float)
```

Sets the local position.

### setRotation

```swift title="Declaration"
public func setRotation(x: Float, y: Float, z: Float)
```

Sets the local Euler rotation in degrees.

### setScale

```swift title="Declaration"
public func setScale(x: Float, y: Float, z: Float)
```

Sets the local scale.

### addChild

```swift title="Declaration"
public func addChild(_ child: TSWObject3D)
```

Adds a child object.

### removeChild

```swift title="Declaration"
public func removeChild(_ child: TSWObject3D)
```

Removes a child object.

Defined in `Sources/ThreeObjC/ThreeObjC.swift` and module `ThreeObjC`.

