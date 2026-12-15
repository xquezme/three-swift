---
title: "ConstNode"
sidebar_label: "ConstNode"
description: "A constant value embedded directly into generated shader code."
---

```swift title="Declaration"
open class ConstNode: InputNode
```

A constant value embedded directly into generated shader code.

## Initializers

### init

```swift title="Declaration"
public override init(_ value: Any, nodeType: String? = nil)
```

Creates a constant node.

### init (2)

```swift title="Declaration"
public convenience init(float value: Float)
```

Creates a float constant node.

### init (3)

```swift title="Declaration"
public convenience init(int value: Int)
```

Creates an integer constant node.

### init (4)

```swift title="Declaration"
public convenience init(uint value: UInt)
```

Creates an unsigned integer constant node.

### init (5)

```swift title="Declaration"
public convenience init(uint value: Int)
```

Creates an unsigned integer constant node from a signed integer.

### init (6)

```swift title="Declaration"
public convenience init(bool value: Bool)
```

Creates a boolean constant node.

## Properties

### isConstNode

```swift title="Declaration"
public var isConstNode: Bool
```

Whether this object is a constant node.

### isWeak

```swift title="Declaration"
public var isWeak = false
```

Whether the constant is an implicit number that adapts to operands.

## Methods

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### float

```swift title="Declaration"
public static func float(_ value: Float) -> ConstNode
```

Creates a float constant.

### nodeObject

```swift title="Declaration"
public static func nodeObject(_ value: Bool) -> ConstNode
```

Returns a non-assignable constant node for a boolean value.

### nodeObject (2)

```swift title="Declaration"
public static func nodeObject(_ value: Int) -> ConstNode
```

Returns a non-assignable constant node for a numeric value.

### nodeObject (3)

```swift title="Declaration"
public static func nodeObject(_ value: Float) -> ConstNode
```

Returns a non-assignable constant node for a float value.

### nodeObject (4)

```swift title="Declaration"
public static func nodeObject(_ value: UInt) -> ConstNode
```

Returns a non-assignable constant node for an unsigned integer value.

### nodeObjectAssignable

```swift title="Declaration"
public static func nodeObjectAssignable(_ value: Bool) -> ConstNode
```

Returns an assignable constant node with an independent instance.

### nodeObjectAssignable (2)

```swift title="Declaration"
public static func nodeObjectAssignable(_ value: Int) -> ConstNode
```

Returns an assignable constant node with an independent instance.

### nodeObjectAssignable (3)

```swift title="Declaration"
public static func nodeObjectAssignable(_ value: Float) -> ConstNode
```

Returns an assignable constant node with an independent instance.

### nodeObjectAssignable (4)

```swift title="Declaration"
public static func nodeObjectAssignable(_ value: UInt) -> ConstNode
```

Returns an assignable constant node with an independent instance.

### nodeObjectAssignable (5)

```swift title="Declaration"
public static func nodeObjectAssignable(_ value: ConstNode) -> ConstNode
```

Returns an assignable copy of a constant node.

### assignableCopy

```swift title="Declaration"
public func assignableCopy() -> ConstNode
```

Returns an independent assignable copy of this constant node.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

