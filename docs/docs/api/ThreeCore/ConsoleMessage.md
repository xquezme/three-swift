---
title: "ConsoleMessage"
sidebar_label: "ConsoleMessage"
description: "A formatted console message."
---

```swift title="Declaration"
public struct ConsoleMessage: Sendable, Equatable
```

A formatted console message.

## Initializers

### init

```swift title="Declaration"
public init(method: ConsoleMethod, message: String)
```

## Properties

### method

```swift title="Declaration"
public let method: ConsoleMethod
```

The method that produced the message.

### message

```swift title="Declaration"
public let message: String
```

The formatted message text.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Utilities/ConsoleUtils.swift` and module `ThreeCore`.

