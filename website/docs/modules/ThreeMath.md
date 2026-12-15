---
title: ThreeMath
sidebar_label: ThreeMath
description: Vectors, matrices, colors, and geometry math following the three.js r187 API.
sidebar_position: 2
---
Vector, matrix, color, and geometry math for Three.swift, following the three.js r187 API.

## Example

```js
const v = new THREE.Vector3( 1, 2, 3 );
const length = v.length();
```

```swift
var v = Vector3(1, 2, 3)
let length = v.length()
```

## Color

```js
const color = new THREE.Color( 0xff0000 );
color.convertLinearToSRGB();
```

```swift
var color = Color(0xFF0000)
color.convertLinearToSRGB()
```
