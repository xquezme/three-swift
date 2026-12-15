---
title: "OrbitCursorStyle"
sidebar_label: "OrbitCursorStyle"
description: "Orbit controls allow the camera to orbit around a target."
---

```swift title="Declaration"
public enum OrbitCursorStyle: String, Sendable, CaseIterable
```

Orbit controls allow the camera to orbit around a target.

Orbit controls perform orbiting, dollying (zooming), and panning. Unlike
`TrackballControls`, they maintain the camera's up direction.

- Orbit: Left mouse / touch: one-finger move.
- Zoom: Middle mouse, or mouse wheel / touch: two-finger spread or squish.
- Pan: Right mouse, or left mouse + ctrl/meta/shift, or arrow keys / touch:
  two-finger move.

Dispatches `change` (and its `objectChange` alias), `start`, and `end`
events through `EventDispatcher`.

```js
const controls = new OrbitControls( camera, renderer.domElement );
camera.position.set( 0, 20, 100 );
controls.update();
```

```swift
let controls = OrbitControls(camera, host)
camera.position.set(0, 20, 100)
controls.update()
```
The cursor style used by `OrbitControls` while the user interacts with the host view.

## Enumeration Cases

### auto

```swift title="Declaration"
case auto
```

Use the host view's default cursor.

### grab

```swift title="Declaration"
case grab
```

Show an open-hand cursor while the user drags.

Defined in `Packages/ThreeAuthoring/Sources/ThreeControls/Navigation/OrbitControls.swift` and module `ThreeControls`.

