---
title: "TypedArrayName"
sidebar_label: "TypedArrayName"
description: "A typed numeric array used by buffer attributes and interleaved buffers."
---

```swift title="Declaration"
public enum TypedArrayName: String, Sendable, CaseIterable
```

A typed numeric array used by buffer attributes and interleaved buffers.

```js
const array = new Float32Array( [ 1, 2, 3, 4 ] );
```

```swift
let array = TypedArray([1, 2, 3, 4], kind: .float32)
```
A JavaScript typed-array constructor name.

## Enumeration Cases

### int8

```swift title="Declaration"
case int8 = "Int8Array"
case uint8 = "Uint8Array"
case uint8Clamped = "Uint8ClampedArray"
case int16 = "Int16Array"
case uint16 = "Uint16Array"
case int32 = "Int32Array"
case uint32 = "Uint32Array"
case float32 = "Float32Array"
case float64 = "Float64Array"
```

## Initializers

### init

```swift title="Declaration"
public init(kind: MathUtils.TypedArrayKind)
```

Creates a typed-array name from a component kind.

## Properties

### kind

```swift title="Declaration"
public var kind: MathUtils.TypedArrayKind
```

The matching typed-array component kind.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Buffers/TypedArray.swift` and module `ThreeCore`.

