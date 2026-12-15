---
title: "TreeMaterialParameters"
sidebar_label: "TreeMaterialParameters"
description: "Bark material parameters for generated trees."
---

```swift title="Declaration"
public struct TreeMaterialParameters: Sendable
```

Bark material parameters for generated trees.

## Properties

### barkColor

```swift title="Declaration"
public var barkColor: Color
```

### barkScale

```swift title="Declaration"
public var barkScale: Vector3
```

## Methods

### createTreeMaterial

```swift title="Declaration"
public func createTreeMaterial() -> MeshStandardMaterial
```

Creates the standard bark material used by generated trees.

Defined in `Packages/ThreeAuthoring/Sources/ThreeHelpers/Generators/TreeGenerator.swift` and module `ThreeHelpers`.

