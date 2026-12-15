---
title: "EXRHeader"
sidebar_label: "EXRHeader"
description: "Metadata parsed from an OpenEXR file header."
---

```swift title="Declaration"
public struct EXRHeader: Sendable, Equatable
```

Metadata parsed from an OpenEXR file header.

## Nested Types

### Channel

```swift title="Declaration"
public struct Channel: Sendable, Equatable
```

One channel declaration from the channel list attribute.

#### Properties

##### name

```swift title="Declaration"
public var name: String
```

The channel name, such as `R`, `G`, `B`, `A`, or `Y`.

##### pixelType

```swift title="Declaration"
public var pixelType: Int
```

The pixel type code: `0` for unsigned integer, `1` for half, `2` for float.

##### pLinear

```swift title="Declaration"
public var pLinear: Bool
```

Whether the channel is perceptually linear.

##### xSampling

```swift title="Declaration"
public var xSampling: Int
```

Horizontal sampling factor.

##### ySampling

```swift title="Declaration"
public var ySampling: Int
```

Vertical sampling factor.

### Box

```swift title="Declaration"
public struct Box: Sendable, Equatable
```

An integer rectangular window attribute.

#### Properties

##### xMin

```swift title="Declaration"
public var xMin: Int
```

##### yMin

```swift title="Declaration"
public var yMin: Int
```

##### xMax

```swift title="Declaration"
public var xMax: Int
```

##### yMax

```swift title="Declaration"
public var yMax: Int
```

### Compression

```swift title="Declaration"
public enum Compression: String, Sendable, Hashable, CaseIterable
```

The compression method stored in the file header.

#### Enumeration Cases

##### noCompression

```swift title="Declaration"
case noCompression = "NO_COMPRESSION"
/// Run-length encoding.
```

No compression.

##### rle

```swift title="Declaration"
case rle = "RLE_COMPRESSION"
/// Per-scanline zlib compression.
```

##### zips

```swift title="Declaration"
case zips = "ZIPS_COMPRESSION"
/// 16-scanline zlib compression.
```

##### zip

```swift title="Declaration"
case zip = "ZIP_COMPRESSION"
/// 32-scanline wavelet and Huffman compression.
```

##### piz

```swift title="Declaration"
case piz = "PIZ_COMPRESSION"
/// 24-bit float compression.
```

##### pxr24

```swift title="Declaration"
case pxr24 = "PXR24_COMPRESSION"
/// 4-by-4 block compression.
```

##### b44

```swift title="Declaration"
case b44 = "B44_COMPRESSION"
/// 4-by-4 block compression with flat areas.
```

##### b44a

```swift title="Declaration"
case b44a = "B44A_COMPRESSION"
/// 32-scanline DWA compression.
```

##### dwaa

```swift title="Declaration"
case dwaa = "DWAA_COMPRESSION"
/// 256-scanline DWA compression.
```

##### dwab

```swift title="Declaration"
case dwab = "DWAB_COMPRESSION"
/// An unknown compression code.
```

##### unknown

```swift title="Declaration"
case unknown = "UNKNOWN_COMPRESSION"
}
```

### LineOrder

```swift title="Declaration"
public enum LineOrder: String, Sendable, Hashable, CaseIterable
```

The line order stored in the file header.

#### Enumeration Cases

##### increasingY

```swift title="Declaration"
case increasingY = "INCREASING_Y"
/// Store scanlines from bottom to top.
```

Store scanlines from top to bottom.

##### decreasingY

```swift title="Declaration"
case decreasingY = "DECREASING_Y"
/// Store scanlines in random order.
```

##### randomY

```swift title="Declaration"
case randomY = "RANDOM_Y"
}
```

## Properties

### compression

```swift title="Declaration"
public var compression: Compression
```

The compression attribute.

### dataWindow

```swift title="Declaration"
public var dataWindow: Box = Box()
```

The data window defining the image bounds.

### displayWindow

```swift title="Declaration"
public var displayWindow: Box = Box()
```

The display window attribute.

### channels

```swift title="Declaration"
public var channels: [Channel]
```

The channel declarations in file order.

### lineOrder

```swift title="Declaration"
public var lineOrder: LineOrder
```

The line order attribute.

### pixelAspectRatio

```swift title="Declaration"
public var pixelAspectRatio: Float
```

The pixel aspect ratio attribute.

### version

```swift title="Declaration"
public var version: Int
```

The file format version byte.

### spec

```swift title="Declaration"
public var spec: Int
```

The file format flag byte.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/XR/EXRLoader.swift` and module `ThreeLoaders`.

