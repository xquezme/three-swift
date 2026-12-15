---
title: "TSWCSMFrustum"
sidebar_label: "TSWCSMFrustum"
description: "Public class TSWCSMFrustum in ThreeSwift."
---

```swift title="Declaration"
public final class TSWCSMFrustum: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### zNear

```swift title="Declaration"
@objc public var zNear: Float
```

### zFar

```swift title="Declaration"
@objc public var zFar: Float
```

### nearVertices

```swift title="Declaration"
@objc public var nearVertices: [TSWVector3]
```

### farVertices

```swift title="Declaration"
@objc public var farVertices: [TSWVector3]
```

## Methods

### setFromProjectionMatrix

```swift title="Declaration"
public func setFromProjectionMatrix(_ projectionMatrix: TSWMatrix4, maxFar: Float) -> [TSWVector3]
```

### split

```swift title="Declaration"
@objc(splitBreaks:) public func split(_ breaks: [Float]) -> [TSWCSMFrustum]
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades.swift` and module `ThreeSwift`.

