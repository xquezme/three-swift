---
title: "ConsoleOutput"
sidebar_label: "ConsoleOutput"
description: "Routes messages to a configurable console sink."
---

```swift title="Declaration"
public enum ConsoleOutput: Sendable
```

Routes messages to a configurable console sink.

```js
THREE.setConsoleFunction( ( method, message, ...params ) => { ... } );
```

```swift
ConsoleOutput.setSink(ConsoleHandlerSink { method, message in
    print("[\(method)] \(message)")
})
```

## Methods

### setSink

```swift title="Declaration"
public static func setSink(_ sink: (any ConsoleSink)?)
```

Installs a console sink used by `log(_:)`, `warn(_:)`, `error(_:)`, and
`warnOnce(_:)`.

### currentSink

```swift title="Declaration"
public static func currentSink() -> (any ConsoleSink)?
```

Returns the installed console sink, or `nil` when the default sink is active.

### log

```swift title="Declaration"
public static func log(_ parts: String...)
```

Writes a log message through the configured console sink.

### warn

```swift title="Declaration"
public static func warn(_ parts: String...)
```

Writes a warning through the configured console sink.

### error

```swift title="Declaration"
public static func error(_ parts: String...)
```

Writes an error through the configured console sink.

### warnOnce

```swift title="Declaration"
public static func warnOnce(_ parts: String...)
```

Writes a warning once per unique message.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Utilities/ConsoleUtils.swift` and module `ThreeCore`.

