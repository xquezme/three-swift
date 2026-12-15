---
title: "NodeSceneContext"
sidebar_label: "NodeSceneContext"
description: "Reusable scene nodes for fog, environment, and lights."
---

```swift title="Declaration"
public final class NodeSceneContext
```

Reusable scene nodes for fog, environment, and lights.

## Initializers

### init

```swift title="Declaration"
public init(scene: Object3D, renderer: (any NodeRenderer)? = nil)
```

Creates a scene context.

## Properties

### scene

```swift title="Declaration"
public let scene: Object3D
```

The target scene.

### renderer

```swift title="Declaration"
public weak var renderer: (any NodeRenderer)?
```

The renderer adapter.

### lightsNode

```swift title="Declaration"
public let lightsNode: NodeLightsNode
```

The lights node for the scene.

### fogNode

```swift title="Declaration"
public var fogNode: NodeFogNode?
```

The fog node for the scene.

### environmentNode

```swift title="Declaration"
public var environmentNode: NodeEnvironmentNode?
```

The environment node for the scene.

### prevFog

```swift title="Declaration"
public var prevFog: AnyObject?
```

The previous scene fog object.

### prevEnvironment

```swift title="Declaration"
public var prevEnvironment: Texture?
```

The previous scene environment texture.

## Methods

### getCacheKey

```swift title="Declaration"
public func getCacheKey() -> Int
```

Returns the combined cache key for lights, environment, and fog.

### update

```swift title="Declaration"
public func update()
```

### getFogNode

```swift title="Declaration"
public func getFogNode() -> NodeFogNode?
```

Creates a fog node from the current scene fog.

### getEnvironmentNode

```swift title="Declaration"
public func getEnvironmentNode() -> NodeEnvironmentNode?
```

Creates an environment node from the current scene environment.

### refreshLightsFromScene

```swift title="Declaration"
public func refreshLightsFromScene()
```

Collects visible lights from the scene and assigns them to the lights node.

Defined in `Packages/ThreeRendering/Sources/ThreeNodes/Nodes/NodesHandler.swift` and module `ThreeNodes`.

