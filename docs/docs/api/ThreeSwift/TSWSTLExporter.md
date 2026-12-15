---
title: "TSWSTLExporter"
sidebar_label: "TSWSTLExporter"
description: "Public class TSWSTLExporter in ThreeSwift."
---

```swift title="Declaration"
public final class TSWSTLExporter: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithBinary:) public init(binary: Bool)
```

### init (2)

```swift title="Declaration"
@objc public override convenience init()
```

## Methods

### parse

```swift title="Declaration"
@objc(parseObject:) public func parse(_ object: TSWObject3D) -> String?
```

### binaryData

```swift title="Declaration"
@objc(binaryDataForObject:) public func binaryData(for object: TSWObject3D) -> Data?
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeExporters/ObjC/TSWExporters.swift` and module `ThreeSwift`.

