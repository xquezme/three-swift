---
title: "LUTImageLoader"
sidebar_label: "LUTImageLoader"
description: "Loads color lookup table images as 3D data textures."
---

```swift title="Declaration"
open class LUTImageLoader: Loader
```

Loads color lookup table images as 3D data textures.

```js
const loader = new LUTImageLoader();
const map = await loader.loadAsync( 'luts/NeutralLUT.png' );
```

```swift
let loader = LUTImageLoader()
let map: LUTImageResult = try await loader.loadAsync("luts/NeutralLUT.png")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### flip

```swift title="Declaration"
public var flip = false
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((LUTImageResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> LUTImageResult
```

### parse

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses raw RGBA byte data into a 3D LUT texture.

### parse (2)

```swift title="Declaration"
public func parse(_ data: [UInt8], size: Int) -> LUTImageResult
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Textures/LUTImageLoader.swift` and module `ThreeLoaders`.

