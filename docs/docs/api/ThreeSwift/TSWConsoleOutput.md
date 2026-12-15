---
title: "TSWConsoleOutput"
sidebar_label: "TSWConsoleOutput"
description: "Public class TSWConsoleOutput in ThreeSwift."
---

```swift title="Declaration"
public final class TSWConsoleOutput: NSObject
```

## Methods

### setSink

```swift title="Declaration"
@objc public static func setSink(_ sink: TSWConsoleSink?)
```

### currentSink

```swift title="Declaration"
@objc public static func currentSink() -> TSWConsoleSink?
```

### log

```swift title="Declaration"
@objc public static func log(_ message: String)
```

### warn

```swift title="Declaration"
@objc public static func warn(_ message: String)
```

### error

```swift title="Declaration"
@objc public static func error(_ message: String)
```

### warnOnce

```swift title="Declaration"
@objc public static func warnOnce(_ message: String)
```

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/ObjC/TSWCoreFacades.swift` and module `ThreeSwift`.

