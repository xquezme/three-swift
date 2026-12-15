---
title: "MaterialXLogSeverity"
sidebar_label: "MaterialXLogSeverity"
description: "The severity of a MaterialX diagnostic entry."
---

```swift title="Declaration"
public enum MaterialXLogSeverity: String, Sendable, Hashable, CaseIterable
```

The severity of a MaterialX diagnostic entry.

## Enumeration Cases

### error

```swift title="Declaration"
case error
```

An error that prevents correct translation.

### warning

```swift title="Declaration"
case warning
```

A warning about a translation detail.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/MaterialX/MaterialXLogSeverity.swift` and module `ThreeLoaders`.

