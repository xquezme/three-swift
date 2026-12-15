---
title: "AttributePackingMethod"
sidebar_label: "AttributePackingMethod"
description: "The packing method stored on a packed buffer attribute."
---

```swift title="Declaration"
public enum AttributePackingMethod: String, Sendable, CaseIterable
```

The packing method stored on a packed buffer attribute.

## Enumeration Cases

### default

```swift title="Declaration"
case `default` = "DEFAULT"
/// Use one-byte octahedral normal encoding.
```

Use the default byte encoding.

### oct1Byte

```swift title="Declaration"
case oct1Byte = "OCT1Byte"
/// Use two-byte octahedral normal encoding.
```

### oct2Byte

```swift title="Declaration"
case oct2Byte = "OCT2Byte"
/// Use angle-based normal encoding.
```

### angles

```swift title="Declaration"
case angles = "ANGLES"
}
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/LoaderOptions.swift` and module `ThreeCore`.

