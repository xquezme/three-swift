---
title: "CurveEditorOptions"
sidebar_label: "CurveEditorOptions"
description: "Options for the curve editor model."
---

```swift title="Declaration"
public struct CurveEditorOptions
```

Options for the curve editor model.

## Properties

### curves

```swift title="Declaration"
public var curves: CurveSet = CurveSet.identity
```

The initial curves.

### activeChannel

```swift title="Declaration"
public var activeChannel: CurveChannel = .rgb
```

The active channel.

### onChange

```swift title="Declaration"
public var onChange: ((CurveSet) -> Void)? = nil
```

The change callback.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

