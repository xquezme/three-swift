---
title: "TSWAtomicMethod"
sidebar_label: "TSWAtomicMethod"
description: "Public class TSWAtomicMethod in ThreeSwift."
---

```swift title="Declaration"
public final class TSWAtomicMethod: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(rawValue: String)
```

## Properties

### rawValue

```swift title="Declaration"
@objc public var rawValue: String
```

### isValid

```swift title="Declaration"
@objc public var isValid: Bool
```

### atomicLoad

```swift title="Declaration"
@objc public static var atomicLoad: TSWAtomicMethod
```

### atomicStore

```swift title="Declaration"
@objc public static var atomicStore: TSWAtomicMethod
```

### atomicAdd

```swift title="Declaration"
@objc public static var atomicAdd: TSWAtomicMethod
```

### atomicSub

```swift title="Declaration"
@objc public static var atomicSub: TSWAtomicMethod
```

### atomicMax

```swift title="Declaration"
@objc public static var atomicMax: TSWAtomicMethod
```

### atomicMin

```swift title="Declaration"
@objc public static var atomicMin: TSWAtomicMethod
```

### atomicAnd

```swift title="Declaration"
@objc public static var atomicAnd: TSWAtomicMethod
```

### atomicOr

```swift title="Declaration"
@objc public static var atomicOr: TSWAtomicMethod
```

### atomicXor

```swift title="Declaration"
@objc public static var atomicXor: TSWAtomicMethod
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWAtomicMethod) -> Bool
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWComputeNodesFacades.swift` and module `ThreeSwift`.

