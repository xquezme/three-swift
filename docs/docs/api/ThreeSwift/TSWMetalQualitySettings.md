---
title: "TSWMetalQualitySettings"
sidebar_label: "TSWMetalQualitySettings"
description: "Public class TSWMetalQualitySettings in ThreeSwift."
---

```swift title="Declaration"
public final class TSWMetalQualitySettings: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    shadowUpdateInterval: Int,
    environmentRefreshInterval: Int,
    uploadBudgetBytes: Int,
    adaptsToDeviceConditions: Bool,
)
```

## Properties

### shadowUpdateInterval

```swift title="Declaration"
@objc public var shadowUpdateInterval: Int
```

### environmentRefreshInterval

```swift title="Declaration"
@objc public var environmentRefreshInterval: Int
```

### uploadBudgetBytes

```swift title="Declaration"
@objc public var uploadBudgetBytes: Int
```

### adaptsToDeviceConditions

```swift title="Declaration"
@objc public var adaptsToDeviceConditions: Bool
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWMetalQualitySettings) -> Bool
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWMetalFeatureFacades.swift` and module `ThreeSwift`.

