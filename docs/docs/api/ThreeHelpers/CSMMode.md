---
title: "CSMMode"
sidebar_label: "CSMMode"
description: "The split mode used by cascaded shadow maps."
---

```swift title="Declaration"
public enum CSMMode: String, Sendable, CaseIterable
```

The split mode used by cascaded shadow maps.

## Enumeration Cases

### practical

```swift title="Declaration"
case practical
```

Logarithmic split distribution.

### uniform

```swift title="Declaration"
case uniform
```

Uniform split distribution.

### optimized

```swift title="Declaration"
case optimized
```

Logarithmic split distribution tuned for perspective cameras.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Lights/CSM.swift` and module `ThreeHelpers`.

