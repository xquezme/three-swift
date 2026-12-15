---
title: "LensflareElement"
sidebar_label: "LensflareElement"
description: "A single flare element used by lens flare effects."
---

```swift title="Declaration"
public final class LensflareElement
```

A single flare element used by lens flare effects.

```js
lensflare.addElement( new LensflareElement( textureFlare0, 512, 0 ) );
```

```swift
let element = LensflareElement(texture: textureFlare0, size: 512, distance: 0)
```

## Initializers

### init

```swift title="Declaration"
public init(texture: Texture, size: Float = 0, distance: Float = 0, color: Color = Color(0xffffff))
```

Creates a lens flare element.

## Properties

### texture

```swift title="Declaration"
public var texture: Texture
```

The flare texture.

### size

```swift title="Declaration"
public var size: Float
```

The flare size in pixels.

### distance

```swift title="Declaration"
public var distance: Float
```

The distance from the light source along the flare axis.

### color

```swift title="Declaration"
public var color: Color
```

The flare tint color.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Effects/LensflareElement.swift` and module `ThreeHelpers`.

