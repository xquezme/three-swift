---
title: "MaterialXCompileContext"
sidebar_label: "MaterialXCompileContext"
description: "Shared node compilation context for a MaterialX document."
---

```swift title="Declaration"
public final class MaterialXCompileContext
```

Shared node compilation context for a MaterialX document.

```js
const uvNode = compileContext.getTexcoordNode( 0 );
```

```swift
let uvNode = compileContext.getTexcoordNode(0)
```

## Initializers

### init

```swift title="Declaration"
public init(
    uvSpace: String = "bottom-left",
    compileRegistry: [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)]? =
        nil,
    nodeLibrary: [String: MaterialXLibraryNode] = [:],
)
```

Creates a compile context for a UV space.

```js
const context = createMaterialXCompileContext( 'top-left' );
```

```swift
let context = MaterialXCompileContext(uvSpace: "top-left")
```

## Properties

### compileRegistry

```swift title="Declaration"
public var compileRegistry: [String: (@Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?)]
```

Compile handlers keyed by MaterialX node category.

### nodeLibrary

```swift title="Declaration"
public var nodeLibrary: [String: MaterialXLibraryNode]
```

Node library entries keyed by MaterialX node category.

### mxToBottomLeftUvSpace

```swift title="Declaration"
public var mxToBottomLeftUvSpace: (@Sendable (Node) -> Node)
```

Maps a UV node into bottom-left UV space.

### mxFromBottomLeftUvSpace

```swift title="Declaration"
public var mxFromBottomLeftUvSpace: (@Sendable (Node) -> Node)
```

Maps a UV node from bottom-left UV space.

### getTexcoordNode

```swift title="Declaration"
public var getTexcoordNode: (@Sendable (Int) -> Node)
```

Returns the texture coordinate node for an index.

### getGeomPropNode

```swift title="Declaration"
public var getGeomPropNode: (@Sendable (String) -> Node?)
```

Returns the geometric property node for a name.

### mxTransformUv

```swift title="Declaration"
public var mxTransformUv: (@Sendable (Node, Node, Node) -> Node)
```

Combines a UV scale, a UV offset, and a UV node.

### mxHextileCoord

```swift title="Declaration"
public var mxHextileCoord:
    (
        @Sendable (Node, Node, Node, Node, Node, Node, Node) -> (
            coords: [Node], ddx: [Node], ddy: [Node], weights: Node
        )
    )
```

Computes three hextile samples.

### mxHextileComputeBlendWeights

```swift title="Declaration"
public var mxHextileComputeBlendWeights: (@Sendable (Node, Node, Node) -> Node)
```

Computes hextile blend weights.

### invertConstantMatrixValues

```swift title="Declaration"
public var invertConstantMatrixValues: (@Sendable ([Float], Int) -> [Float]?)
```

Inverts a constant matrix.

### identityMat3Values

```swift title="Declaration"
public var identityMat3Values: [Float] = materialXIdentityMat3Values
```

The identity matrix values for a 3x3 matrix.

### identityMat4Values

```swift title="Declaration"
public var identityMat4Values: [Float] = materialXIdentityMat4Values
```

The identity matrix values for a 4x4 matrix.

## Methods

### colorSpaceFunction

```swift title="Declaration"
public func colorSpaceFunction(source: String?, target: String?) -> (@Sendable (Node) -> Node)?
```

Applies the registered color space function for a source and target color space.

### makeCompileRegistry

```swift title="Declaration"
public static func makeCompileRegistry() -> [String: (
    @Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?
)]
```

Creates the default MaterialX compile handler registry.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

