---
title: "ShaderInterpolation"
sidebar_label: "ShaderInterpolation"
description: "The interpolation mode of a varying."
---

```swift title="Declaration"
public enum ShaderInterpolation: String, CaseIterable, Sendable
```

The interpolation mode of a varying.

## Enumeration Cases

### smooth

```swift title="Declaration"
case smooth
```

Perspective-correct interpolation.

### flat

```swift title="Declaration"
case flat
```

No interpolation; the provoking vertex value is used.

### centroid

```swift title="Declaration"
case centroid
```

Perspective-correct interpolation with centroid sampling.

Defined in `Packages/ThreeFoundation/Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

