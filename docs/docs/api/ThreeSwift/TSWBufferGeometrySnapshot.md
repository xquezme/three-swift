---
title: "TSWBufferGeometrySnapshot"
sidebar_label: "TSWBufferGeometrySnapshot"
description: "Public class TSWBufferGeometrySnapshot in ThreeSwift."
---

```swift title="Declaration"
public final class TSWBufferGeometrySnapshot: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(geometry: TSWGeometry)
```

## Properties

### id

```swift title="Declaration"
@objc public var id: Int
```

### name

```swift title="Declaration"
@objc public var name: String
```

### type

```swift title="Declaration"
@objc public var type: TSWGeometryType
```

### attributes

```swift title="Declaration"
@objc public var attributes: [String: TSWBufferAttributeSnapshot]
```

### morphAttributes

```swift title="Declaration"
@objc public var morphAttributes: [String: [TSWBufferAttributeSnapshot]]
```

### boundingBox

```swift title="Declaration"
@objc public var boundingBox: TSWBox3?
```

### boundingSphere

```swift title="Declaration"
@objc public var boundingSphere: TSWSphere?
```

### index

```swift title="Declaration"
@objc public var index: TSWBufferAttributeSnapshot?
```

### groups

```swift title="Declaration"
@objc public var groups: [TSWGeometryGroup]
```

### drawRange

```swift title="Declaration"
@objc public var drawRange: TSWDrawRange
```

### morphTargetsRelative

```swift title="Declaration"
@objc public var morphTargetsRelative: Bool
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/ObjC/TSWSnapshotFacades.swift` and module `ThreeSwift`.

