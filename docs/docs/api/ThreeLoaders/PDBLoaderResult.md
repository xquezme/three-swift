---
title: "PDBLoaderResult"
sidebar_label: "PDBLoaderResult"
description: "Parsed atoms, bonds, and geometries for a PDB file."
---

```swift title="Declaration"
public struct PDBLoaderResult
```

Parsed atoms, bonds, and geometries for a PDB file.

## Properties

### geometryAtoms

```swift title="Declaration"
public var geometryAtoms: BufferGeometry
```

Atom point positions and colors.

### geometryBonds

```swift title="Declaration"
public var geometryBonds: BufferGeometry
```

Bond line positions.

### atoms

```swift title="Declaration"
public var atoms: [PDBAtom]
```

Parsed atom records.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/Models/PDBLoader.swift` and module `ThreeLoaders`.

