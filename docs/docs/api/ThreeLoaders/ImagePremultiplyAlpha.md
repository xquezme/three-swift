---
title: "ImagePremultiplyAlpha"
sidebar_label: "ImagePremultiplyAlpha"
description: "The alpha premultiplication mode of an image bitmap."
---

```swift title="Declaration"
public enum ImagePremultiplyAlpha: String, Sendable, Hashable, CaseIterable
```

The alpha premultiplication mode of an image bitmap.

## Enumeration Cases

### none

```swift title="Declaration"
case none
```

Keep the decoded alpha values.

### premultiply

```swift title="Declaration"
case premultiply
```

Multiply the color channels by alpha.

### default

```swift title="Declaration"
case `default`
```

Use the platform default mode.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Data/ImagePremultiplyAlpha.swift` and module `ThreeLoaders`.

