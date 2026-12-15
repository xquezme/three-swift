---
title: "LineJoin"
sidebar_label: "LineJoin"
description: "The shape of the corner between two line segments."
---

```swift title="Declaration"
public enum LineJoin: String, Sendable, Hashable, CaseIterable
```

The shape of the corner between two line segments.

## Enumeration Cases

### round

```swift title="Declaration"
case round
```

Round the corner.

### bevel

```swift title="Declaration"
case bevel
```

Bevel the corner.

### miter

```swift title="Declaration"
case miter
```

Extend the corner to a sharp point.

Defined in `Packages/ThreeRendering/Sources/ThreeMaterials/Core/LineJoin.swift` and module `ThreeMaterials`.

