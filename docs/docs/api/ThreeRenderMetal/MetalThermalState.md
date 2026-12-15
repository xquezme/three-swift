---
title: "MetalThermalState"
sidebar_label: "MetalThermalState"
description: "A thermal pressure level reported by the operating system."
---

```swift title="Declaration"
public enum MetalThermalState: Sendable, Equatable, CaseIterable
```

A thermal pressure level reported by the operating system.

## Enumeration Cases

### nominal

```swift title="Declaration"
case nominal
```

The thermal state is nominal.

### fair

```swift title="Declaration"
case fair
```

The device is slightly warm.

### serious

```swift title="Declaration"
case serious
```

The device is hot and should reduce optional work.

### critical

```swift title="Declaration"
case critical
```

The device is critically hot and should reduce work further.

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Core/MetalQuality.swift` and module `ThreeRenderMetal`.

