---
title: "SPZLoader"
sidebar_label: "SPZLoader"
description: "Loads compressed 3D Gaussian splat .spz files into geometry."
---

```swift title="Declaration"
open class SPZLoader: Loader
```

Loads compressed 3D Gaussian splat `.spz` files into geometry.

```js
const loader = new SPZLoader();
const geometry = await loader.loadAsync( 'scene.spz' );
```

```swift
let loader = SPZLoader()
let geometry: BufferGeometry = try await loader.loadAsync("scene.spz")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### spzMagic

```swift title="Declaration"
public static let spzMagic: UInt32 = 0x5053_474E
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((BufferGeometry) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads an SPZ file from a URL.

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

Parses raw or gzip-compressed SPZ v1-v3 data.

### parse (2)

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Core/SPZLoader.swift` and module `ThreeLoaders`.

