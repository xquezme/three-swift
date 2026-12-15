---
title: "FileLoaderResponseType"
sidebar_label: "FileLoaderResponseType"
description: "The expected response type of a FileLoader request."
---

```swift title="Declaration"
public enum FileLoaderResponseType: String, Sendable, CaseIterable
```

The expected response type of a `FileLoader` request.

## Enumeration Cases

### automatic

```swift title="Declaration"
case automatic = ""
/// Decode text using the MIME type and default text encoding.
```

Decode text using the MIME type and default text encoding.

### text

```swift title="Declaration"
case text
```

### arrayBuffer

```swift title="Declaration"
case arrayBuffer = "arraybuffer"
/// Parse JSON into Foundation objects.
```

Return raw bytes as a `Data` value.

### json

```swift title="Declaration"
case json
```

### blob

```swift title="Declaration"
case blob
```

Return raw bytes as a `Data` value.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Data/FileLoader.swift` and module `ThreeLoaders`.

