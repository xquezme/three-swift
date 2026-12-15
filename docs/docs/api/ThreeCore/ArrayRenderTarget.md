---
title: "ArrayRenderTarget"
sidebar_label: "ArrayRenderTarget"
description: "A render target backed by array texture storage."
---

```swift title="Declaration"
public final class ArrayRenderTarget: RenderTarget
```

A render target backed by array texture storage.

```js
const target = new THREE.ArrayRenderTarget( 32, 32, 4 );
```

```swift
let target = ArrayRenderTarget(32, 32, 4)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: Int = 1,
    _ height: Int = 1,
    _ depth: Int = 1,
    _ options: Options = Options(),
)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> ArrayRenderTarget
```

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/RenderTargets/ArrayRenderTarget.swift` and module `ThreeCore`.

