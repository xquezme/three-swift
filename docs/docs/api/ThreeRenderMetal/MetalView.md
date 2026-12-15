---
title: "MetalView"
sidebar_label: "MetalView"
description: "A SwiftUI view that hosts a PlatformMetalView and MetalRenderHost."
---

```swift title="Declaration"
public struct MetalView: View, Sendable
```

A SwiftUI view that hosts a `PlatformMetalView` and `MetalRenderHost`.

The view creates and starts a render host when SwiftUI mounts it. It updates the host's
scene, camera, and callbacks when SwiftUI updates the view, and disposes the host when
SwiftUI removes the view.

```swift
struct ContentView: View {
    var body: some View {
        MetalView(scene: scene, camera: camera)
    }
}
```

## Properties

### body

```swift title="Declaration"
public var body: some View
```

Defined in `Packages/ThreeMetal/Sources/ThreeRenderMetal/Platform/MetalView.swift` and module `ThreeRenderMetal`.

