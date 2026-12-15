---
title: "LUTCubeLoader"
sidebar_label: "LUTCubeLoader"
description: "Loads Adobe Cube LUT (.cube) files."
---

```swift title="Declaration"
open class LUTCubeLoader: Loader
```

Loads Adobe Cube LUT (`.cube`) files.

```js
const loader = new LUTCubeLoader();
const map = await loader.loadAsync( 'luts/Bourbon 64.CUBE' );
```

```swift
let loader = LUTCubeLoader()
let map: LUTCubeResult = try await loader.loadAsync("luts/Bourbon 64.CUBE")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### type

```swift title="Declaration"
public var type: TextureDataType = UnsignedByteType
```

The texture data type. Use `UnsignedByteType` or `FloatType`.

## Methods

### setType

```swift title="Declaration"
public func setType(_ type: TextureDataType) -> Self
```

Sets the texture data type.

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((LUTCubeResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads a `.cube` LUT from a URL.

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

### parse

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses `.cube` text into a 3D LUT.

### parse (2)

```swift title="Declaration"
public func parse(_ input: String) throws -> LUTCubeResult
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Textures/LUTCubeLoader.swift` and module `ThreeLoaders`.

