---
title: "TSWAudioContext"
sidebar_label: "TSWAudioContext"
description: "Public class TSWAudioContext in ThreeSwift."
---

```swift title="Declaration"
public final class TSWAudioContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

### init (2)

```swift title="Declaration"
public convenience init(format: AVAudioFormat?)
```

### init (3)

```swift title="Declaration"
public convenience init(format: AVAudioFormat?, now: @escaping () -> Float)
```

## Properties

### engine

```swift title="Declaration"
@objc public var engine: AVAudioEngine
```

### destination

```swift title="Declaration"
@objc public var destination: AVAudioMixerNode
```

### processingFormat

```swift title="Declaration"
@objc public var processingFormat: AVAudioFormat
```

### currentTime

```swift title="Declaration"
@objc public var currentTime: Float
```

### sampleRate

```swift title="Declaration"
@objc public var sampleRate: Double
```

### isRunning

```swift title="Declaration"
@objc public var isRunning: Bool
```

### isOfflineRendering

```swift title="Declaration"
@objc public var isOfflineRendering: Bool
```

## Methods

### getContext

```swift title="Declaration"
@objc public static func getContext() -> TSWAudioContext
```

### setContext

```swift title="Declaration"
public static func setContext(_ context: TSWAudioContext)
```

### attach

```swift title="Declaration"
public func attach(_ node: AVAudioNode)
```

### start

```swift title="Declaration"
public func start() throws
```

### startOffline

```swift title="Declaration"
public func startOffline(format: AVAudioFormat?, maximumFrameCount: AVAudioFrameCount) throws
```

### renderOffline

```swift title="Declaration"
public func renderOffline(_ frameCount: AVAudioFrameCount) throws -> AVAudioPCMBuffer
```

### stop

```swift title="Declaration"
@objc public func stop()
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeExporters/ObjC/TSWExportAudioFacades.swift` and module `ThreeSwift`.

