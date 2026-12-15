---
title: "TSWNodeCachedProgram"
sidebar_label: "TSWNodeCachedProgram"
description: "Public class TSWNodeCachedProgram in ThreeSwift."
---

```swift title="Declaration"
public final class TSWNodeCachedProgram: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    programKey: String,
    builder: TSWNodeBuilder,
    program: TSWNodeProgram?,
    uniformsGroups: [TSWNodeUniformsGroup],
    uniforms: [String: TSWNodeUniform],
    uniformsList: [String],
    updateNodes: [TSWNode],
    outputNode: TSWNode?,
    fogNode: TSWNodeFogNode?,
    environmentNode: TSWNodeEnvironmentNode?,
    lightsNode: TSWNodeLightsNode?,
)
```

## Properties

### programKey

```swift title="Declaration"
@objc public var programKey: String
```

### builder

```swift title="Declaration"
@objc public var builder: TSWNodeBuilder
```

### program

```swift title="Declaration"
@objc public var program: TSWNodeProgram?
```

### uniformsGroups

```swift title="Declaration"
@objc public var uniformsGroups: [TSWNodeUniformsGroup]
```

### uniforms

```swift title="Declaration"
@objc public var uniforms: [String: TSWNodeUniform]
```

### uniformsList

```swift title="Declaration"
@objc public var uniformsList: [String]
```

### updateNodes

```swift title="Declaration"
@objc public var updateNodes: [TSWNode]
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

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/ObjC/TSWNodeFacades3.swift` and module `ThreeSwift`.

