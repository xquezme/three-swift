---
title: "PDBAtom"
sidebar_label: "PDBAtom"
description: "One parsed atom from a PDB file."
---

```swift title="Declaration"
public struct PDBAtom: Sendable, Equatable
```

One parsed atom from a PDB file.

## Initializers

### init

```swift title="Declaration"
public init(x: Float, y: Float, z: Float, color: [Int], element: String)
```

Creates an atom record.

## Properties

### x

```swift title="Declaration"
public var x: Float
```

The atom X coordinate.

### y

```swift title="Declaration"
public var y: Float
```

The atom Y coordinate.

### z

```swift title="Declaration"
public var z: Float
```

The atom Z coordinate.

### color

```swift title="Declaration"
public var color: [Int]
```

The CPK color channels in the 0...255 range.

### element

```swift title="Declaration"
public var element: String
```

The element name.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Models/PDBAtom.swift` and module `ThreeLoaders`.

