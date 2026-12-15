---
title: "TSWRenderer"
sidebar_label: "TSWRenderer"
description: "Public class TSWRenderer in ThreeSwift."
---

```swift title="Declaration"
public final class TSWRenderer: NSObject
```

## Properties

### toneMapping

```swift title="Declaration"
@objc public var toneMapping: Int
```

### toneMappingExposure

```swift title="Declaration"
@objc public var toneMappingExposure: Float
```

### shadowMapEnabled

```swift title="Declaration"
@objc public var shadowMapEnabled: Bool
```

### clearColorHex

```swift title="Declaration"
@objc public var clearColorHex: UInt32
```

### clearAlpha

```swift title="Declaration"
@objc public var clearAlpha: Float
```

### deviceName

```swift title="Declaration"
@objc public var deviceName: String
```

### renderedFrameCount

```swift title="Declaration"
@objc public var renderedFrameCount: Int
```

### geometryUploadCount

```swift title="Declaration"
@objc public var geometryUploadCount: Int
```

### textureUploadCount

```swift title="Declaration"
@objc public var textureUploadCount: Int
```

### shaderLibraryCompilationCount

```swift title="Declaration"
@objc public var shaderLibraryCompilationCount: Int
```

### pipelineCompilationCount

```swift title="Declaration"
@objc public var pipelineCompilationCount: Int
```

### bufferAllocationCount

```swift title="Declaration"
@objc public var bufferAllocationCount: Int
```

### synchronousGPUWaitCount

```swift title="Declaration"
@objc public var synchronousGPUWaitCount: Int
```

### isCapturing

```swift title="Declaration"
@objc public var isCapturing: Bool
```

### qualitySettings

```swift title="Declaration"
@objc public var qualitySettings: TSWMetalQualitySettings
```

### effectiveQuality

```swift title="Declaration"
@objc public var effectiveQuality: TSWMetalQualitySettings
```

### onQualityChange

```swift title="Declaration"
@objc public var onQualityChange: ((TSWMetalQualitySettings) -> Void)?
```

## Methods

### setSize

```swift title="Declaration"
@objc(sizeWidth:height:) public func setSize(width: Int, height: Int)
```

### setClearColor

```swift title="Declaration"
@objc(setClearColorHex:alpha:) public func setClearColor(_ hex: UInt32, alpha: Float)
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(_ scene: TSWScene, camera: TSWObject3D)
```

### clear

```swift title="Declaration"
@objc public func clear()
```

### flush

```swift title="Declaration"
@objc public func flush()
```

### stopCapture

```swift title="Declaration"
@objc public func stopCapture()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### makeArgumentBuffer

```swift title="Declaration"
public func makeArgumentBuffer(
    arguments: [MTLArgumentDescriptor],
    bufferIndex: Int,
    additionalLength: Int,
    storageMode: MTLStorageMode,
) throws -> TSWMetalArgumentBuffer
```

### makeIndirectCommandBuffer

```swift title="Declaration"
public func makeIndirectCommandBuffer(
    maximumCommandCount: Int,
    commandTypes: MTLIndirectCommandType,
    inheritPipelineState: Bool,
    inheritBuffers: Bool,
    maxVertexBufferBindCount: Int,
    maxFragmentBufferBindCount: Int,
    label: String?,
    bufferIndex: Int,
) throws -> TSWMetalIndirectCommandBuffer
```

### makeResidencySet

```swift title="Declaration"
public func makeResidencySet(label: String?, initialCapacity: Int) throws -> TSWMetalResidencySet
```

### attachResidencySet

```swift title="Declaration"
public func attachResidencySet(_ set: TSWMetalResidencySet)
```

### detachResidencySet

```swift title="Declaration"
public func detachResidencySet(_ set: TSWMetalResidencySet)
```

### updateQuality

```swift title="Declaration"
public func updateQuality(thermalState: TSWMetalThermalState?, lowPowerMode: NSNumber?)
```

### compute

```swift title="Declaration"
@objc(computeNode:) public func compute(_ node: TSWComputeNode) -> Bool
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/ObjC/TSWRenderer.swift` and module `ThreeSwift`.

