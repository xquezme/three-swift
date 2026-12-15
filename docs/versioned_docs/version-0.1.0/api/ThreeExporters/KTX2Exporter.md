---
title: "KTX2Exporter"
sidebar_label: "KTX2Exporter"
description: "An exporter for KTX2."
---

```swift title="Declaration"
public final class KTX2Exporter
```

An exporter for KTX2.

The exporter writes a single-level KTX2 container for `DataTexture` and
`Data3DTexture` inputs with RGBA, RG, or Red format, `UnsignedByteType`,
`HalfFloatType`, or `FloatType` data, and sRGB or linear color spaces.

```js
const exporter = new KTX2Exporter();
const result = await exporter.parse( dataTexture );
```

```swift
let exporter = KTX2Exporter()
let result = try exporter.parse(dataTexture)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new KTX2 exporter.

## Methods

### parse

```swift title="Declaration"
public func parse(_ texture: Texture) throws -> Data
```

Parses the given data texture and generates a KTX2 container.

Render target export through a renderer is not available because the
renderer module is separate; pass a data texture instead.

```js
const exporter = new KTX2Exporter();
const result = await exporter.parse( dataTexture );
```

```swift
let exporter = KTX2Exporter()
let result = try exporter.parse(dataTexture)
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ texture: Texture) async throws -> Data
```

Asynchronously parses the given data texture and generates a KTX2 container.

```js
const exporter = new KTX2Exporter();
const result = await exporter.parse( dataTexture );
```

```swift
let exporter = KTX2Exporter()
let result = try await exporter.parseAsync(dataTexture)
```

Defined in `Sources/ThreeExporters/KTX2Exporter.swift` and module `ThreeExporters`.

