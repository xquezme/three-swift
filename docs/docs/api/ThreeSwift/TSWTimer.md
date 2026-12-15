---
title: "TSWTimer"
sidebar_label: "TSWTimer"
description: "Public class TSWTimer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWTimer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(now: @escaping () -> Float)
```

## Methods

### connect

```swift title="Declaration"
@objc public func connect()
```

### disconnect

```swift title="Declaration"
@objc public func disconnect()
```

### getDelta

```swift title="Declaration"
@objc public func getDelta() -> Float
```

### getElapsed

```swift title="Declaration"
@objc public func getElapsed() -> Float
```

### getTimescale

```swift title="Declaration"
@objc public func getTimescale() -> Float
```

### setTimescale

```swift title="Declaration"
public func setTimescale(_ timescale: Float) -> TSWTimer
```

### reset

```swift title="Declaration"
public func reset() -> TSWTimer
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### update

```swift title="Declaration"
public func update() -> TSWTimer
```

### update (2)

```swift title="Declaration"
public func update(timestamp: Float) -> TSWTimer
```

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/ObjC/TSWCoreFacades.swift` and module `ThreeSwift`.

