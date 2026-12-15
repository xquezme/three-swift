---
title: "GLTFParser"
sidebar_label: "GLTFParser"
description: "The parser used by GLTFLoader to convert glTF JSON and binary data into"
---

```swift title="Declaration"
public final class GLTFParser
```

The parser used by `GLTFLoader` to convert glTF JSON and binary data into
ThreeSwift objects.

The parser is exposed on the `GLTF` result and carries the decoded JSON
document in `json`.

```js
const gltf = await loader.loadAsync( 'models/scene.gltf' );
console.log( gltf.parser.json.asset.version );
```

```swift
let gltf = try await loader.loadAsync("models/scene.gltf")
print(gltf.parser.json["asset"] ?? "")
```

## Properties

### json

```swift title="Declaration"
public let json: [String: Any]
```

The raw glTF JSON document.

Defined in `Sources/ThreeLoaders/GLTFLoaderParser.swift` and module `ThreeLoaders`.

