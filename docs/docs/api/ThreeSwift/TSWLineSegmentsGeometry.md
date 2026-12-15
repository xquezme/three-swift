---
title: "TSWLineSegmentsGeometry"
sidebar_label: "TSWLineSegmentsGeometry"
description: "Public class TSWLineSegmentsGeometry in ThreeSwift."
---

```swift title="Declaration"
public final class TSWLineSegmentsGeometry: TSWGeometry
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### setPositions

```swift title="Declaration"
@discardableResult @objc(setPositions:) public func setPositions(_ array: [Float]) -> TSWLineSegmentsGeometry
```

### setColors

```swift title="Declaration"
@discardableResult @objc(setColors:) public func setColors(_ array: [Float]) -> TSWLineSegmentsGeometry
```

### fromWireframeGeometry

```swift title="Declaration"
@discardableResult @objc public func fromWireframeGeometry(_ geometry: TSWGeometry) -> TSWLineSegmentsGeometry
```

### fromEdgesGeometry

```swift title="Declaration"
@discardableResult @objc public func fromEdgesGeometry(_ geometry: TSWGeometry) -> TSWLineSegmentsGeometry
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWGeometry.swift` and module `ThreeSwift`.

