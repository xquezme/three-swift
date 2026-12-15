---
title: "NodeShaderParameters"
sidebar_label: "NodeShaderParameters"
description: "Native shader parameters populated by NodesHandler.updateShaderParameters(builder:parameters:)."
---

```swift title="Declaration"
public final class NodeShaderParameters
```

Native shader parameters populated by `NodesHandler.updateShaderParameters(builder:parameters:)`.

```js
const parameters = {};
handler.updateShaderParameters( builder, parameters );
```

```swift
let parameters = NodeShaderParameters()
handler.updateShaderParameters(builder: builder, parameters: parameters)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates empty shader parameters.

## Properties

### program

```swift title="Declaration"
public var program: NodeProgram?
```

The native node program.

### shaderProgram

```swift title="Declaration"
public var shaderProgram: NodeShaderProgram?
```

The generated Metal program.

### metalSource

```swift title="Declaration"
public var metalSource: String = ""
/// The vertex function name.
```

The generated Metal source.

### vertexFunction

```swift title="Declaration"
public var vertexFunction: String = ""
/// The fragment function name.
```

### fragmentFunction

```swift title="Declaration"
public var fragmentFunction: String = ""
/// Node uniforms referenced by the program.
```

### uniforms

```swift title="Declaration"
public var uniforms: [String: NodeUniform] = [:]
```

### uniformsList

```swift title="Declaration"
public var uniformsList: [String] = []
```

Uniform names in program order.

### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup] = []
```

Uniform groups for the program.

### bufferAttributes

```swift title="Declaration"
public var bufferAttributes: [NodeBufferAttribute] = []
```

Geometry attributes applied from builder state.

### outputNode

```swift title="Declaration"
public var outputNode: Node?
```

The material output node.

### fogNode

```swift title="Declaration"
public var fogNode: NodeFogNode?
```

The scene fog node.

### environmentNode

```swift title="Declaration"
public var environmentNode: NodeEnvironmentNode?
```

The scene environment node.

### lightsNode

```swift title="Declaration"
public var lightsNode: NodeLightsNode?
```

The scene lights node.

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

The geometry used for the build.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

