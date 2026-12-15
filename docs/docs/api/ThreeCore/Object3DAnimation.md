---
title: "Object3DAnimation"
sidebar_label: "Object3DAnimation"
description: "An animation clip attached to an Object3D."
---

```swift title="Declaration"
public protocol Object3DAnimation: AnyObject
```

An animation clip attached to an `Object3D`.

Animation modules conform their clip types to this protocol so `Object3D`
stores typed clip references without depending on higher modules.

## Properties

### name

```swift title="Declaration"
var name: String
```

The clip name.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/Object3DAnimation.swift` and module `ThreeCore`.

