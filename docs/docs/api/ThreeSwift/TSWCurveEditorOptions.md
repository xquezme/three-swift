---
title: "TSWCurveEditorOptions"
sidebar_label: "TSWCurveEditorOptions"
description: "Public class TSWCurveEditorOptions in ThreeSwift."
---

```swift title="Declaration"
public class TSWCurveEditorOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCurves:activeChannel:onChange:) public init(
    curves: TSWCurveSet,
    activeChannel: TSWCurveChannel,
    onChange: ((TSWCurveSet) -> Void)?,
)
```

## Properties

### curves

```swift title="Declaration"
@objc public var curves: TSWCurveSet
```

### activeChannel

```swift title="Declaration"
@objc public var activeChannel: TSWCurveChannel
```

### onChange

```swift title="Declaration"
@objc public var onChange: ((TSWCurveSet) -> Void)?
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWHelperFacades1.swift` and module `ThreeSwift`.

