---
title: "TypedArray"
sidebar_label: "TypedArray"
description: "Public struct TypedArray in ThreeCore."
---

```swift title="Declaration"
public struct TypedArray: Sendable, Equatable
```

## Initializers

### init

```swift title="Declaration"
public init()
```

### init (2)

```swift title="Declaration"
public init(_ values: [Float], kind: MathUtils.TypedArrayKind = .float32)
```

### init (3)

```swift title="Declaration"
public init?(name: TypedArrayName, buffer: Data = Data())
```

Creates a typed-array view sized from a byte buffer.

### init (4)

```swift title="Declaration"
public init(kind: MathUtils.TypedArrayKind, length: Int)
```

### init (5)

```swift title="Declaration"
public init(
    buffer: TypedArrayBuffer,
    kind: MathUtils.TypedArrayKind,
    byteOffset: Int = 0,
    length: Int? = nil,
)
```

## Properties

### kind

```swift title="Declaration"
public let kind: MathUtils.TypedArrayKind
```

The component kind of this typed array.

### buffer

```swift title="Declaration"
public let buffer: TypedArrayBuffer
```

The shared byte buffer backing this view.

### byteOffset

```swift title="Declaration"
public let byteOffset: Int
```

The byte offset of this view into its buffer.

### length

```swift title="Declaration"
public let length: Int
```

The number of elements in this view.

### byteLength

```swift title="Declaration"
public var byteLength: Int
```

The number of bytes in this view.

### elements

```swift title="Declaration"
public var elements: [Float]
```

Returns all elements as an array of `Float` values.

## Methods

### float32

```swift title="Declaration"
public static func float32(_ values: [Float]) -> TypedArray
```

### uint8

```swift title="Declaration"
public static func uint8(_ values: [UInt8]) -> TypedArray
```

### uint8Clamped

```swift title="Declaration"
public static func uint8Clamped(_ values: [UInt8]) -> TypedArray
```

### int8

```swift title="Declaration"
public static func int8(_ values: [Int8]) -> TypedArray
```

### uint16

```swift title="Declaration"
public static func uint16(_ values: [UInt16]) -> TypedArray
```

### int16

```swift title="Declaration"
public static func int16(_ values: [Int16]) -> TypedArray
```

### uint32

```swift title="Declaration"
public static func uint32(_ values: [UInt32]) -> TypedArray
```

### int32

```swift title="Declaration"
public static func int32(_ values: [Int32]) -> TypedArray
```

### setElement

```swift title="Declaration"
public func setElement(at index: Int, _ value: Float)
```

Sets one element without going through subscript writeback.

### set

```swift title="Declaration"
public func set(_ values: [Float], offset: Int = 0)
```

Places the given values at the given offset.

### set (2)

```swift title="Declaration"
public func set(_ values: TypedArray, offset: Int = 0)
```

Copies values from another typed array, converting to this array's kind.

### toArray

```swift title="Declaration"
public func toArray() -> [Float]
```

Returns all elements as an array of `Float` values.

### float32Array

```swift title="Declaration"
@_spi(ThreeSwiftInternal) public func float32Array(
    stride: Int? = nil,
    offset: Int = 0,
    itemSize: Int = 1,
    count: Int? = nil,
) -> [Float]
```

### copyFloat32

```swift title="Declaration"
@_spi(ThreeSwiftInternal) public func copyFloat32(
    to destination: UnsafeMutablePointer<Float>,
    stride: Int? = nil,
    offset: Int = 0,
    itemSize: Int = 1,
    count: Int? = nil,
    destinationStride: Int? = nil,
)
```

### rawBytes

```swift title="Declaration"
@_spi(ThreeSwiftInternal) public func rawBytes() -> [UInt8]
```

### withRawBytes

```swift title="Declaration"
@_spi(ThreeSwiftInternal) public func withRawBytes(_ body: (UnsafeRawBufferPointer) -> Void)
```

Accesses the raw storage bytes of this view without creating a temporary array.

### copyRawBytes

```swift title="Declaration"
@_spi(ThreeSwiftInternal) public func copyRawBytes(to destination: UnsafeMutableRawPointer, byteCount: Int? = nil)
```

Copies raw storage bytes into a destination without a temporary array.

### copy

```swift title="Declaration"
public func copy() -> TypedArray
```

Returns a deep copy of the bytes visible in this view.

### operator ==

```swift title="Declaration"
public static func == (lhs: TypedArray, rhs: TypedArray) -> Bool
```

## Subscripts

### subscript

```swift title="Declaration"
public subscript(index: Int) -> Float
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Buffers/TypedArray.swift` and module `ThreeCore`.

