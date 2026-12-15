---
title: "TSWNodeFogNode"
sidebar_label: "TSWNodeFogNode"
description: "Public class TSWNodeFogNode in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeFogNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(kind: String, color: TSWColor, near: Float, far: Float, density: Float)
```

## Properties

### linear

```swift title="Declaration"
@objc public static let linear = NodeFogNode.Kind.linear.rawValue
```

### exp2

```swift title="Declaration"
@objc public static let exp2 = NodeFogNode.Kind.exp2.rawValue
```

### kind

```swift title="Declaration"
@objc public var kind: String
```

### colorUniform

```swift title="Declaration"
@objc public var colorUniform: TSWUniformNode
```

### nearUniform

```swift title="Declaration"
@objc public var nearUniform: TSWUniformNode
```

### farUniform

```swift title="Declaration"
@objc public var farUniform: TSWUniformNode
```

### densityUniform

```swift title="Declaration"
@objc public var densityUniform: TSWUniformNode
```

### color

```swift title="Declaration"
@objc public var color: TSWColor
```

### near

```swift title="Declaration"
@objc public var near: Float
```

### far

```swift title="Declaration"
@objc public var far: Float
```

### density

```swift title="Declaration"
@objc public var density: Float
```

## Methods

### setValues

```swift title="Declaration"
public func setValues(color: TSWColor, near: Float, far: Float, density: Float)
```

### apply

```swift title="Declaration"
public func apply(to baseSnippet: String, builder: TSWNodeBuilder) -> String
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

