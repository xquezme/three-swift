---
title: "ImageBitmapOptions"
sidebar_label: "ImageBitmapOptions"
description: "Options configuring how an image bitmap is decoded."
---

```swift title="Declaration"
public struct ImageBitmapOptions: Sendable, Equatable
```

Options configuring how an image bitmap is decoded.

This mirrors the `options` object accepted by the browser `createImageBitmap`
API. Native decoding applies `resizeWidth`/`resizeHeight` through ImageIO
thumbnails, `imageOrientation` by flipping the decoded image, and
`premultiplyAlpha` by scaling the color channels by alpha.

```js
const loader = new THREE.ImageBitmapLoader();
loader.setOptions( { premultiplyAlpha: 'premultiply', resizeWidth: 128 } );
```

```swift
let loader = ImageBitmapLoader()
loader.setOptions(ImageBitmapOptions(premultiplyAlpha: .premultiply, resizeWidth: 128))
```

## Properties

### imageOrientation

```swift title="Declaration"
public var imageOrientation: ImageOrientation?
```

The image orientation.

### premultiplyAlpha

```swift title="Declaration"
public var premultiplyAlpha: ImagePremultiplyAlpha
```

The alpha premultiplication mode.

### resizeWidth

```swift title="Declaration"
public var resizeWidth: Int?
```

The target decode width.

### resizeHeight

```swift title="Declaration"
public var resizeHeight: Int?
```

The target decode height.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Data/ImageBitmapLoader.swift` and module `ThreeLoaders`.

