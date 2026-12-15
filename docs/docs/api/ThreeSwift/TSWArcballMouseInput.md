---
title: "TSWArcballMouseInput"
sidebar_label: "TSWArcballMouseInput"
description: "Public class TSWArcballMouseInput in ThreeSwift."
---

```swift title="Declaration"
public final class TSWArcballMouseInput: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(buttonIndex: Int)
```

### init (2)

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

### isWheel

```swift title="Declaration"
@objc public var isWheel: Bool
```

### buttonIndex

```swift title="Declaration"
@objc public var buttonIndex: Int
```

### wheel

```swift title="Declaration"
@objc public static var wheel: TSWArcballMouseInput
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWArcballMouseInput) -> Bool
```

### button

```swift title="Declaration"
@objc(buttonWithIndex:) public static func button(_ index: Int) -> TSWArcballMouseInput
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWTextureControlsFacades.swift` and module `ThreeSwift`.

