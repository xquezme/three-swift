---
title: "TSWArrayCamera"
sidebar_label: "TSWArrayCamera"
description: "Public class TSWArrayCamera in ThreeSwift."
---

```swift title="Declaration"
public final class TSWArrayCamera: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(cameras: [TSWPerspectiveCamera])
```

## Properties

### isMultiViewCamera

```swift title="Declaration"
@objc public var isMultiViewCamera: Bool
```

### cameras

```swift title="Declaration"
@objc public var cameras: [TSWPerspectiveCamera]
```

### subCameras

```swift title="Declaration"
@objc public var subCameras: [TSWPerspectiveCamera]
```

### perCameraFrustumCulled

```swift title="Declaration"
@objc public var perCameraFrustumCulled: Bool
```

### fov

```swift title="Declaration"
@objc public var fov: Float
```

### aspect

```swift title="Declaration"
@objc public var aspect: Float
```

### near

```swift title="Declaration"
@objc public var near: Float
```

### far

```swift title="Declaration"
@objc public var far: Float
```

### zoom

```swift title="Declaration"
@objc public var zoom: Float
```

## Methods

### updateProjectionMatrix

```swift title="Declaration"
@objc public func updateProjectionMatrix()
```

Defined in `Packages/ThreeRendering/Sources/ThreeObjects/ObjC/TSWObjectFacades.swift` and module `ThreeSwift`.

