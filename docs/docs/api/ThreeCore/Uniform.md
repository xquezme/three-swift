---
title: "Uniform"
sidebar_label: "Uniform"
description: "A global shader uniform value."
---

```swift title="Declaration"
public final class Uniform
```

A global shader uniform value.

```js
uniforms: {
  time: { value: 1.0 },
  resolution: new THREE.Uniform( new THREE.Vector2() )
};
```

```swift
let uniforms: [Uniform] = [
    Uniform(1.0),
    Uniform(Vector2())
]
```

## Initializers

### init

```swift title="Declaration"
public init(_ value: Any)
```

## Properties

### value

```swift title="Declaration"
public var value: Any
```

The uniform value.

## Methods

### get

```swift title="Declaration"
public func get<Value>(_ type: Value.Type = Value.self) -> Value?
```

Returns the value when it matches the requested type.

### set

```swift title="Declaration"
public func set<Value>(_ newValue: Value) -> Self
```

Replaces the value with a typed value.

### clone

```swift title="Declaration"
public func clone() -> Uniform
```

Returns a new uniform with copied values from this instance.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Uniforms/Uniform.swift` and module `ThreeCore`.

