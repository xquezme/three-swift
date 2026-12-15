---
title: "InspectorValueSpan"
sidebar_label: "InspectorValueSpan"
description: "A native equivalent of an inspector value span holding display text."
---

```swift title="Declaration"
public final class InspectorValueSpan
```

A native equivalent of an inspector value span holding display text.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty value span.

## Properties

### text

```swift title="Declaration"
public var text: String?
```

The span text content.

## Methods

### info

```swift title="Declaration"
public func info(_ text: String) -> InspectorInfoIcon
```

Adds an info icon to a value span and returns the icon.

```js
info( description, '### Title\nDescription' );
```

```swift
(description).info("### Title\nDescription")
```

### getText

```swift title="Declaration"
public func getText() -> String?
```

Returns the text content of an inspector element.

### setText

```swift title="Declaration"
public func setText(_ text: String?)
```

Sets the text content of an inspector element when it changes.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Inspector/InspectorUtilities.swift` and module `ThreeHelpers`.

