---
title: "TextGeometry"
sidebar_label: "TextGeometry"
description: "Generates text geometry from a typeface."
---

```swift title="Declaration"
public final class TextGeometry: ExtrudeGeometry
```

Generates text geometry from a typeface.

```js
const geometry = new TextGeometry( 'Hello three.js!', { font, size: 80, depth: 5, curveSegments: 12 } );
```

```swift
let geometry = TextGeometry("Hello three.js!", options: .init(font: font, size: 80, depth: 5, curveSegments: 12))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options
```

#### Properties

##### font

```swift title="Declaration"
public var font: Font?
```

##### size

```swift title="Declaration"
public var size: Float
```

##### depth

```swift title="Declaration"
public var depth: Float
```

##### curveSegments

```swift title="Declaration"
public var curveSegments: Float
```

##### steps

```swift title="Declaration"
public var steps: Float
```

##### bevelEnabled

```swift title="Declaration"
public var bevelEnabled: Bool
```

##### bevelThickness

```swift title="Declaration"
public var bevelThickness: Float
```

##### bevelSize

```swift title="Declaration"
public var bevelSize: Float
```

##### bevelOffset

```swift title="Declaration"
public var bevelOffset: Float
```

##### bevelSegments

```swift title="Declaration"
public var bevelSegments: Float
```

##### direction

```swift title="Declaration"
public var direction: TextDirection
```

## Initializers

### init

```swift title="Declaration"
public init(_ text: String, options: Options = Options())
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Data/TextGeometry.swift` and module `ThreeLoaders`.

