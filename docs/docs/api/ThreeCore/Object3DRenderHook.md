---
title: "Object3DRenderHook"
sidebar_label: "Object3DRenderHook"
description: "A callback invoked before or after an object is rendered."
---

```swift title="Declaration"
public typealias Object3DRenderHook =
(
_ renderer: (any RenderHookRenderer)?,
_ scene: (any RenderHookScene)?,
_ camera: (any RenderHookCamera)?,
_ geometry: (any RenderHookGeometry)?,
_ material: (any RenderHookMaterial)?,
_ group: (any RenderHookObject)?
) -> Void
```

A callback invoked before or after an object is rendered.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/RenderHook.swift` and module `ThreeCore`.

