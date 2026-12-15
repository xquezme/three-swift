---
title: "ShadowRenderHook"
sidebar_label: "ShadowRenderHook"
description: "A callback invoked before or after an object is rendered to a shadow map."
---

```swift title="Declaration"
public typealias ShadowRenderHook =
(
_ renderer: (any RenderHookRenderer)?,
_ object: Object3D,
_ camera: (any RenderHookCamera)?,
_ shadowCamera: (any RenderHookCamera)?,
_ geometry: (any RenderHookGeometry)?,
_ depthMaterial: (any RenderHookMaterial)?,
_ group: (any RenderHookObject)?
) -> Void
```

A callback invoked before or after an object is rendered to a shadow map.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/RenderHook.swift` and module `ThreeCore`.

