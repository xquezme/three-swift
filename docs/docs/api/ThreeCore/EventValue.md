---
title: "EventValue"
sidebar_label: "EventValue"
description: "A typed payload value attached to an event."
---

```swift title="Declaration"
public enum EventValue: Equatable, ExpressibleByStringLiteral, ExpressibleByIntegerLiteral,
ExpressibleByFloatLiteral, ExpressibleByBooleanLiteral
```

A typed payload value attached to an event.

```js
const event = new THREE.Event( 'start' );
event.message = 'ready';
```

```swift
let event = Event("start", details: ["message": "ready"])
let message = event.value("message", as: String.self)
```

## Enumeration Cases

### string

```swift title="Declaration"
case string(String)
```

### int

```swift title="Declaration"
case int(Int)
```

### double

```swift title="Declaration"
case double(Double)
```

### float

```swift title="Declaration"
case float(Float)
```

### bool

```swift title="Declaration"
case bool(Bool)
```

### object

```swift title="Declaration"
case object(AnyObject)
```

### payload

```swift title="Declaration"
case payload(any EventPayload)
```

### array

```swift title="Declaration"
case array([EventValue])
```

### dictionary

```swift title="Declaration"
case dictionary([String: EventValue])
```

## Initializers

### init

```swift title="Declaration"
public init(stringLiteral value: String)
```

### init (2)

```swift title="Declaration"
public init(integerLiteral value: Int)
```

### init (3)

```swift title="Declaration"
public init(floatLiteral value: Double)
```

### init (4)

```swift title="Declaration"
public init(booleanLiteral value: Bool)
```

### init (5)

```swift title="Declaration"
public init(_ value: String)
```

### init (6)

```swift title="Declaration"
public init(_ value: Int)
```

### init (7)

```swift title="Declaration"
public init(_ value: Double)
```

### init (8)

```swift title="Declaration"
public init(_ value: Float)
```

### init (9)

```swift title="Declaration"
public init(_ value: Bool)
```

### init (10)

```swift title="Declaration"
public init(_ value: AnyObject)
```

### init (11)

```swift title="Declaration"
public init<Payload: EventPayload>(_ payload: Payload)
```

## Methods

### operator ==

```swift title="Declaration"
public static func == (lhs: EventValue, rhs: EventValue) -> Bool
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Events/EventValue.swift` and module `ThreeCore`.

