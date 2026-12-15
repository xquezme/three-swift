---
title: "MaterialType"
sidebar_label: "MaterialType"
description: "Built-in material type names."
---

```swift title="Declaration"
public enum MaterialType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
CustomStringConvertible
```

Built-in material type names.

Use `custom(_:)` for application-specific subclasses. String literals resolve
to the matching built-in case or to `custom(_:)`.

## Enumeration Cases

### material

```swift title="Declaration"
case material
```

### meshBasicMaterial

```swift title="Declaration"
case meshBasicMaterial
```

### meshDepthMaterial

```swift title="Declaration"
case meshDepthMaterial
```

### meshDistanceMaterial

```swift title="Declaration"
case meshDistanceMaterial
```

### meshLambertMaterial

```swift title="Declaration"
case meshLambertMaterial
```

### meshMatcapMaterial

```swift title="Declaration"
case meshMatcapMaterial
```

### meshNormalMaterial

```swift title="Declaration"
case meshNormalMaterial
```

### meshPhongMaterial

```swift title="Declaration"
case meshPhongMaterial
```

### meshStandardMaterial

```swift title="Declaration"
case meshStandardMaterial
```

### meshPhysicalMaterial

```swift title="Declaration"
case meshPhysicalMaterial
```

### meshToonMaterial

```swift title="Declaration"
case meshToonMaterial
```

### pointsMaterial

```swift title="Declaration"
case pointsMaterial
```

### lineBasicMaterial

```swift title="Declaration"
case lineBasicMaterial
```

### lineDashedMaterial

```swift title="Declaration"
case lineDashedMaterial
```

### spriteMaterial

```swift title="Declaration"
case spriteMaterial
```

### shadowMaterial

```swift title="Declaration"
case shadowMaterial
```

### shaderMaterial

```swift title="Declaration"
case shaderMaterial
```

### rawShaderMaterial

```swift title="Declaration"
case rawShaderMaterial
```

### ldrawConditionalLineMaterial

```swift title="Declaration"
case ldrawConditionalLineMaterial
```

### nodeMaterial

```swift title="Declaration"
case nodeMaterial
```

### meshBasicNodeMaterial

```swift title="Declaration"
case meshBasicNodeMaterial
```

### nodeMaterialInstance

```swift title="Declaration"
case nodeMaterialInstance
```

### woodNodeMaterial

```swift title="Declaration"
case woodNodeMaterial
```

### custom

```swift title="Declaration"
case custom(String)
```

## Initializers

### init

```swift title="Declaration"
public init?(rawValue: String)
```

### init (2)

```swift title="Declaration"
public init(_ rawValue: String)
```

### init (3)

```swift title="Declaration"
public init(stringLiteral value: String)
```

## Properties

### rawValue

```swift title="Declaration"
public var rawValue: String
```

### description

```swift title="Declaration"
public var description: String
```

## Methods

### method

```swift title="Declaration"
public static func < (lhs: MaterialType, rhs: MaterialType) -> Bool
```

## Type Aliases

### RawValue

```swift title="Declaration"
public typealias RawValue = String
```

Defined in `Packages/ThreeRendering/Sources/ThreeMaterials/Core/MaterialType.swift` and module `ThreeMaterials`.

