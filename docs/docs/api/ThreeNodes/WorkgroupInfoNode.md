---
title: "WorkgroupInfoNode"
sidebar_label: "WorkgroupInfoNode"
description: "A workgroup-scoped shared array used by compute nodes."
---

```swift title="Declaration"
public final class WorkgroupInfoNode: Node
```

A workgroup-scoped shared array used by compute nodes.

```js
const shared = workgroupArray( 'uint', 8 );
```

```swift
let shared = WorkgroupInfoNode("uint", 8)
```

## Initializers

### init

```swift title="Declaration"
public init(scope: ComputeScope = .workgroup, bufferType: String, bufferCount: Int)
```

Creates a workgroup array node.

### init (2)

```swift title="Declaration"
public convenience init(_ type: String, _ count: Int)
```

Creates a workgroup-scoped shared array.

## Properties

### scope

```swift title="Declaration"
public var scope: ComputeScope
```

The address space scope.

### bufferType

```swift title="Declaration"
public var bufferType: String
```

The element type.

### bufferCount

```swift title="Declaration"
public var bufferCount: Int
```

The number of elements in the array.

### isAtomic

```swift title="Declaration"
public var isAtomic: Bool = false
```

Whether the array elements are atomic.

### isWorkgroupInfoNode

```swift title="Declaration"
public var isWorkgroupInfoNode: Bool
```

Whether this object is a workgroup info node.

### elementType

```swift title="Declaration"
public var elementType: String
```

The element type.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### getElementType

```swift title="Declaration"
override public func getElementType(_ builder: NodeBuilder) -> String
```

### setName

```swift title="Declaration"
public func setName(_ name: String) -> Self
```

Sets the node name.

### setScope

```swift title="Declaration"
public func setScope(_ scope: ComputeScope) -> Self
```

Sets the address space scope.

### setAtomic

```swift title="Declaration"
public func setAtomic(_ value: Bool) -> Self
```

Marks the array elements as atomic.

### toAtomic

```swift title="Declaration"
public func toAtomic() -> Self
```

Marks the array elements as atomic.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### element

```swift title="Declaration"
public override func element(_ index: Node) -> WorkgroupInfoElementNode
```

Accesses one array element by node index.

### element (2)

```swift title="Declaration"
public override func element(_ index: Int) -> WorkgroupInfoElementNode
```

Accesses one array element by a constant index.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

