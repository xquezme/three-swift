---
title: "TextureHelper"
sidebar_label: "TextureHelper"
description: "Displays a texture as a debug plane or box."
---

```swift title="Declaration"
public class TextureHelper: Mesh
```

Displays a texture as a debug plane or box.

```js
const helper = new TextureHelper( texture, 2, 1 );
scene.add( helper );
```

```swift
let helper = TextureHelper(texture, width: 2, height: 1)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public init(_ texture: Texture, width: Float = 1, height: Float = 1, depth: Float = 1)
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### texture

```swift title="Declaration"
public let texture: Texture
```

### width

```swift title="Declaration"
public let width: Float
```

### height

```swift title="Declaration"
public let height: Float
```

### depth

```swift title="Declaration"
public let depth: Float
```

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Pipeline/TextureHelper.swift` and module `ThreeHelpers`.

