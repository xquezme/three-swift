---
title: "TextureFormat"
sidebar_label: "TextureFormat"
description: "The pixel format of texture data."
---

```swift title="Declaration"
public enum TextureFormat: Int, Sendable, Hashable
```

The pixel format of texture data.

```js
const renderTarget = new THREE.WebGLRenderTarget( 1, 1, { format: THREE.RGBAFormat } );
```

```swift
let renderTarget = RenderTarget(1, 1, .init(format: RGBAFormat))
```

## Enumeration Cases

### alpha

```swift title="Declaration"
case alpha = 1021
```

### red

```swift title="Declaration"
case red = 1028
```

### redInteger

```swift title="Declaration"
case redInteger = 1029
```

### rg

```swift title="Declaration"
case rg = 1030
```

### rgInteger

```swift title="Declaration"
case rgInteger = 1031
```

### rgb

```swift title="Declaration"
case rgb = 1022
```

### rgbInteger

```swift title="Declaration"
case rgbInteger = 1032
```

### rgba

```swift title="Declaration"
case rgba = 1023
```

### rgbaInteger

```swift title="Declaration"
case rgbaInteger = 1033
```

### depth

```swift title="Declaration"
case depth = 1026
```

### depthStencil

```swift title="Declaration"
case depthStencil = 1027
```

### rgbPVRTC2BPPV1

```swift title="Declaration"
case rgbPVRTC2BPPV1 = 35841
```

### rgbaPVRTC2BPPV1

```swift title="Declaration"
case rgbaPVRTC2BPPV1 = 35843
```

### rgbPVRTC4BPPV1

```swift title="Declaration"
case rgbPVRTC4BPPV1 = 35840
```

### rgbaPVRTC4BPPV1

```swift title="Declaration"
case rgbaPVRTC4BPPV1 = 35842
```

Defined in `Sources/ThreeCore/TextureFormat.swift` and module `ThreeCore`.

