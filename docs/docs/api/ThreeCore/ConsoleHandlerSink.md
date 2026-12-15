---
title: "ConsoleHandlerSink"
sidebar_label: "ConsoleHandlerSink"
description: "A console sink that forwards messages to a closure."
---

```swift title="Declaration"
public struct ConsoleHandlerSink: ConsoleSink, Sendable
```

A console sink that forwards messages to a closure.

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @Sendable (_ method: String, _ message: String) -> Void)
```

## Properties

### handler

```swift title="Declaration"
public let handler: @Sendable (_ method: String, _ message: String) -> Void
```

The handler called with a method name and formatted message.

## Methods

### write

```swift title="Declaration"
public func write(_ message: ConsoleMessage)
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Utilities/ConsoleUtils.swift` and module `ThreeCore`.

