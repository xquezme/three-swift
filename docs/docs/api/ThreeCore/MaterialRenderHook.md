---
title: "MaterialRenderHook"
sidebar_label: "MaterialRenderHook"
description: "A callback invoked before a material is rendered."
---

```swift title="Declaration"
public typealias MaterialRenderHook =
(
_ renderer: (any RenderHookRenderer)?,
_ scene: (any RenderHookScene)?,
_ camera: (any RenderHookCamera)?,
_ geometry: (any RenderHookGeometry)?,
_ object: (any RenderHookObject)?,
_ group: (any RenderHookObject)?
) -> Void
```

A callback invoked before a material is rendered.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Core/RenderHook.swift` and module `ThreeCore`.

