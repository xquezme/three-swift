---
title: "TSWNodeShaderParameters"
sidebar_label: "TSWNodeShaderParameters"
description: "Public class TSWNodeShaderParameters in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeShaderParameters: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### program

```swift title="Declaration"
@objc public var program: TSWNodeProgram?
```

### shaderProgram

```swift title="Declaration"
@objc public var shaderProgram: TSWNodeShaderProgram?
```

### metalSource

```swift title="Declaration"
@objc public var metalSource: String
```

### vertexFunction

```swift title="Declaration"
@objc public var vertexFunction: String
```

### fragmentFunction

```swift title="Declaration"
@objc public var fragmentFunction: String
```

### uniforms

```swift title="Declaration"
@objc public var uniforms: [String: TSWNodeUniform]
```

### uniformsList

```swift title="Declaration"
@objc public var uniformsList: [String]
```

### uniformsGroups

```swift title="Declaration"
@objc public var uniformsGroups: [TSWNodeUniformsGroup]
```

### bufferAttributes

```swift title="Declaration"
@objc public var bufferAttributes: [TSWNodeBufferAttribute]
```

### outputNode

```swift title="Declaration"
@objc public var outputNode: TSWNode?
```

### fogNode

```swift title="Declaration"
@objc public var fogNode: TSWNodeFogNode?
```

### environmentNode

```swift title="Declaration"
@objc public var environmentNode: TSWNodeEnvironmentNode?
```

### lightsNode

```swift title="Declaration"
@objc public var lightsNode: TSWNodeLightsNode?
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry?
```

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

