---
title: "TSWPropertyBindingTarget"
sidebar_label: "TSWPropertyBindingTarget"
description: "Public class TSWPropertyBindingTarget in ThreeSwift."
---

```swift title="Declaration"
public final class TSWPropertyBindingTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### path

```swift title="Declaration"
@objc public var path: String
```

### parsedPath

```swift title="Declaration"
@objc public var parsedPath: TSWPropertyBindingParsedPath?
```

### rootNode

```swift title="Declaration"
@objc public var rootNode: TSWAnimationRoot?
```

## Methods

### getValue

```swift title="Declaration"
public func getValue(_ buffer: [Float], offset: Int) -> [NSNumber]
```

### setValue

```swift title="Declaration"
public func setValue(_ buffer: [Float], offset: Int)
```

### bind

```swift title="Declaration"
@objc public func bind()
```

### unbind

```swift title="Declaration"
@objc public func unbind()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreePostprocessing/ObjC/TSWAnimationPostEffectsFacades.swift` and module `ThreeSwift`.

