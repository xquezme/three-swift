---
title: "AsciiEffect"
sidebar_label: "AsciiEffect"
description: "Renders a scene into a character-cell ASCII frame."
---

```swift title="Declaration"
public final class AsciiEffect
```

Renders a scene into a character-cell ASCII frame.

```js
const effect = new AsciiEffect( renderer, ' .:-=+*#%@' );
effect.render( scene, camera );
```

```swift
let effect = AsciiEffect(renderer: renderer)
effect.render(scene: scene, camera: camera)
let frame = effect.lastFrame
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

ASCII rendering options.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### resolution

```swift title="Declaration"
public var resolution: Float = 0.15
```

The fraction of the frame size used for the character grid.

##### scale

```swift title="Declaration"
public var scale: Float = 1
```

The scale divider applied to the character grid density.

##### invert

```swift title="Declaration"
public var invert: Bool = false
```

Whether to invert the luminance mapping.

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer, charSet: String = " .:-=+*#%@", options: Options = Options())
```

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### charSet

```swift title="Declaration"
public let charSet: String
```

### options

```swift title="Declaration"
public let options: Options
```

### lastFrame

```swift title="Declaration"
public private(set) var lastFrame: String = ""
public private(set) var width: Int = 0
```

### height

```swift title="Declaration"
public private(set) var height: Int = 0
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(_ width: Int, _ height: Int)
```

Resizes the renderer and target frame.

### render

```swift title="Declaration"
public func render(scene: Scene, camera: Camera)
```

Renders the scene and converts the frame into ASCII characters.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the internal render target.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Effects/AsciiEffect.swift` and module `ThreeHelpers`.

