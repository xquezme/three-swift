---
title: "LoaderResultTypeMismatchError"
sidebar_label: "LoaderResultTypeMismatchError"
description: "An error thrown when a loader returns a value that does not match the requested result type."
---

```swift title="Declaration"
public struct LoaderResultTypeMismatchError: Error, LocalizedError, Sendable, Equatable
```

An error thrown when a loader returns a value that does not match the requested result type.

## Initializers

### init

```swift title="Declaration"
public init(url: String, expected: String)
```

## Properties

### url

```swift title="Declaration"
public let url: String
```

The URL passed to the loader.

### expected

```swift title="Declaration"
public let expected: String
```

The expected result type name.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/Loader.swift` and module `ThreeCore`.

